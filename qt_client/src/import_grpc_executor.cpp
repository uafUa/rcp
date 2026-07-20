// SPDX-License-Identifier: GPL-3.0-only

#include "import_grpc_executor.h"

#include <QtGrpc/QGrpcCallReply>
#include <QtGrpc/QGrpcClientStream>
#include <QtGrpc/QGrpcStatus>

#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSet>

#include <limits>

namespace {
recipe::TaxonomyTypeGadget::TaxonomyType taxonomyType(TaxonomyKind kind)
{
    using Type = recipe::TaxonomyTypeGadget::TaxonomyType;
    switch (kind) {
    case TaxonomyKind::Tag: return Type::TAXONOMY_TYPE_TAG;
    case TaxonomyKind::Ingredient: return Type::TAXONOMY_TYPE_INGREDIENT;
    case TaxonomyKind::Category: return Type::TAXONOMY_TYPE_CATEGORY;
    }
    return Type::TAXONOMY_TYPE_CATEGORY;
}

void addTaxonomies(const QList<TaxonomyNodeData> &nodes,
                   QHash<QString, TaxonomyNodeData> &output)
{
    for (const auto &node : nodes) {
        output.insert(importNameKey(node.name), node);
        addTaxonomies(node.children, output);
    }
}

QString conflictId(const ImportRecipeData &recipe)
{
    return QStringLiteral("recipe:%1:%2")
        .arg(recipe.sourceIndex).arg(importNameKey(recipe.name));
}
}

ImportGrpcExecutor::ImportGrpcExecutor(recipe::RecipeService::Client *client,
                                       ImportExecutionPlan plan,
                                       QObject *parent)
    : QObject(parent)
    , m_client(client)
    , m_plan(std::move(plan))
{
}

void ImportGrpcExecutor::start()
{
    if (!m_client || !m_plan.prepared || m_plan.prepared->recipes.isEmpty()) {
        fail(tr("The import plan is empty."));
        return;
    }
    initializeReferences();
    prepareNextRecipe();
}

void ImportGrpcExecutor::initializeReferences()
{
    for (const auto &item : m_plan.references.recipes)
        m_recipes.insert(importNameKey(item.name), {item.id, item.name});
    for (const auto &item : m_plan.references.units) {
        m_units.insert(importUnitKey(item.name), item);
        m_units.insert(importUnitKey(item.abbreviation), item);
    }
    addTaxonomies(m_plan.references.categories, m_categories);
    addTaxonomies(m_plan.references.tags, m_tags);
    addTaxonomies(m_plan.references.ingredientTaxonomies,
                  m_ingredientTaxonomies);
    for (const auto &item : m_plan.references.masterIngredients) {
        if (item.id > 0)
            m_masters.insert(importNameKey(item.name), item.id);
    }
}

void ImportGrpcExecutor::prepareNextRecipe()
{
    if (m_stopped)
        return;
    if (m_recipeIndex >= m_plan.prepared->recipes.size()) {
        m_secondPassIndex = 0;
        persistSecondPass();
        return;
    }

    const auto &source = m_plan.prepared->recipes.at(m_recipeIndex);
    const auto resolution = m_plan.resolutions.constFind(conflictId(source));
    if (resolution != m_plan.resolutions.cend()
        && resolution->action == ImportConflictAction::Skip) {
        ++m_result.skipped;
        ++m_recipeIndex;
        prepareNextRecipe();
        return;
    }

    m_currentFinalName = source.name;
    m_currentTargetId = 0;
    m_currentUpdated = false;
    if (resolution != m_plan.resolutions.cend()
        && resolution->action == ImportConflictAction::Rename) {
        m_currentFinalName = uniqueName(resolution->renameTo);
    } else {
        const auto existing = m_recipes.constFind(importNameKey(source.name));
        if (existing != m_recipes.cend()) {
            m_currentTargetId = existing->first;
            m_currentUpdated = true;
        }
    }

    emit progress(tr("Preparing %1 (%2 of %3)...")
                      .arg(m_currentFinalName)
                      .arg(m_recipeIndex + 1)
                      .arg(m_plan.prepared->recipes.size()));

    m_taxonomyRequirements.clear();
    m_masterRequirements.clear();
    QSet<QString> taxonomyKeys;
    const auto appendTaxonomy = [this, &taxonomyKeys](TaxonomyKind kind,
                                                       const QString &name) {
        const QString trimmed = name.trimmed();
        const QString key = QStringLiteral("%1:%2")
                                .arg(static_cast<int>(kind))
                                .arg(importNameKey(trimmed));
        if (!trimmed.isEmpty() && !taxonomyKeys.contains(key)) {
            taxonomyKeys.insert(key);
            m_taxonomyRequirements.append({kind, trimmed});
        }
    };
    for (const QString &name : source.effectiveCategories())
        appendTaxonomy(TaxonomyKind::Category, name);
    for (const QString &name : source.effectiveTags())
        appendTaxonomy(TaxonomyKind::Tag, name);

    QSet<QString> masterKeys;
    for (const auto *ingredient : source.ingredients()) {
        MasterRequirement requirement;
        requirement.name = ingredient->hasMasterIngredient
            && !ingredient->masterIngredient.name.trimmed().isEmpty()
            ? ingredient->masterIngredient.name.trimmed()
            : ingredient->name.trimmed();
        if (ingredient->hasMasterIngredient) {
            requirement.taxonomyNames = ingredient->masterIngredient.taxonomyNames;
            requirement.legacyCategory = ingredient->masterIngredient.legacyCategory;
        }
        for (const QString &name : requirement.taxonomyNames)
            appendTaxonomy(TaxonomyKind::Ingredient, name);
        const QString key = importNameKey(requirement.name);
        if (!requirement.name.isEmpty() && !masterKeys.contains(key)) {
            masterKeys.insert(key);
            m_masterRequirements.append(std::move(requirement));
        }
    }

    m_taxonomyIndex = 0;
    ensureNextTaxonomy();
}

void ImportGrpcExecutor::ensureNextTaxonomy()
{
    if (m_stopped)
        return;
    while (m_taxonomyIndex < m_taxonomyRequirements.size()) {
        const auto requirement = m_taxonomyRequirements.at(m_taxonomyIndex++);
        auto &cache = taxonomyCache(requirement.kind);
        const QString key = importNameKey(requirement.name);
        if (cache.contains(key))
            continue;

        recipe::TaxonomyNode node;
        node.setTaxonomyType(taxonomyType(requirement.kind));
        node.setName(requirement.name);
        recipe::CreateTaxonomyRequest request;
        request.setTaxonomy(node);
        auto reply = m_client->CreateTaxonomy(request);
        auto *pointer = reply.get();
        connect(pointer, &QGrpcCallReply::finished, pointer,
                [this, requirement, reply = std::move(reply)](
                    const QGrpcStatus &status) {
            if (!status.isOk()) {
                fail(statusMessage(status));
                return;
            }
            const auto response = reply->read<recipe::CreateTaxonomyResponse>();
            if (!response || response->hasError() || !response->hasId_proto()) {
                fail(response && response->hasError()
                         ? response->error() : tr("Taxonomy creation failed."));
                return;
            }
            TaxonomyNodeData data;
            data.id = response->id_proto();
            data.kind = requirement.kind;
            data.name = requirement.name;
            taxonomyCache(requirement.kind).insert(importNameKey(data.name), data);
            ensureNextTaxonomy();
        }, Qt::SingleShotConnection);
        return;
    }

    m_masterIndex = 0;
    ensureNextMaster();
}

void ImportGrpcExecutor::ensureNextMaster()
{
    if (m_stopped)
        return;
    while (m_masterIndex < m_masterRequirements.size()) {
        const auto requirement = m_masterRequirements.at(m_masterIndex++);
        const QString key = importNameKey(requirement.name);
        if (m_masters.contains(key))
            continue;

        recipe::MasterIngredient master;
        master.setName(requirement.name);
        if (!requirement.legacyCategory.trimmed().isEmpty())
            master.setCategory(requirement.legacyCategory);
        else if (!requirement.taxonomyNames.isEmpty())
            master.setCategory(requirement.taxonomyNames.first());
        QList<recipe::TaxonomyNode> taxonomies;
        for (const QString &name : requirement.taxonomyNames) {
            const auto found = m_ingredientTaxonomies.constFind(importNameKey(name));
            if (found != m_ingredientTaxonomies.cend())
                taxonomies.append(taxonomyProto(found.value()));
        }
        master.setIngredientTaxonomies(std::move(taxonomies));

        auto reply = m_client->CreateMasterIngredient(master);
        auto *pointer = reply.get();
        connect(pointer, &QGrpcCallReply::finished, pointer,
                [this, requirement, reply = std::move(reply)](
                    const QGrpcStatus &status) {
            if (!status.isOk()) {
                fail(statusMessage(status));
                return;
            }
            const auto response = reply->read<recipe::CreateMasterIngredientResponse>();
            if (!response || response->hasError() || !response->hasId_proto()) {
                fail(response && response->hasError()
                         ? response->error() : tr("Master ingredient creation failed."));
                return;
            }
            m_masters.insert(importNameKey(requirement.name), response->id_proto());
            ensureNextMaster();
        }, Qt::SingleShotConnection);
        return;
    }
    persistCurrentRecipe();
}

void ImportGrpcExecutor::persistCurrentRecipe()
{
    const auto &source = m_plan.prepared->recipes.at(m_recipeIndex);
    recipe::Recipe proto = buildRecipe(source, m_currentFinalName, false);
    if (m_currentUpdated)
        proto.setId_proto(m_currentTargetId);

    if (m_currentUpdated) {
        auto reply = m_client->UpdateRecipe(proto);
        auto *pointer = reply.get();
        connect(pointer, &QGrpcCallReply::finished, pointer,
                [this, proto = std::move(proto), reply = std::move(reply)](
                    const QGrpcStatus &status) mutable {
            if (!status.isOk()) {
                fail(statusMessage(status));
                return;
            }
            const auto response = reply->read<recipe::UpdateRecipeResponse>();
            if (!response || response->hasError() || !response->hasSuccess()
                || !response->success()) {
                fail(response && response->hasError()
                         ? response->error() : tr("Recipe update failed."));
                return;
            }
            ++m_result.updated;
            const qint64 id = m_currentTargetId;
            const auto &source = m_plan.prepared->recipes.at(m_recipeIndex);
            for (const QString &key : source.referenceKeys())
                m_importedIds.insert(key, id);
            m_importedIds.insert(importNameKey(m_currentFinalName), id);
            m_recipes.insert(importNameKey(m_currentFinalName),
                             {id, m_currentFinalName});
            m_result.recipeIds.append(id);
            m_entries.append({source.sourceIndex, id, m_currentFinalName,
                              true, std::move(proto)});
            ++m_recipeIndex;
            prepareNextRecipe();
        }, Qt::SingleShotConnection);
        return;
    }

    auto reply = m_client->CreateRecipe(proto);
    auto *pointer = reply.get();
    connect(pointer, &QGrpcCallReply::finished, pointer,
            [this, proto = std::move(proto), reply = std::move(reply)](
                const QGrpcStatus &status) mutable {
        if (!status.isOk()) {
            fail(statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::CreateRecipeResponse>();
        if (!response || response->hasError() || !response->hasId_proto()) {
            fail(response && response->hasError()
                     ? response->error() : tr("Recipe creation failed."));
            return;
        }
        const qint64 id = response->id_proto();
        proto.setId_proto(id);
        ++m_result.created;
        const auto &source = m_plan.prepared->recipes.at(m_recipeIndex);
        for (const QString &key : source.referenceKeys())
            m_importedIds.insert(key, id);
        m_importedIds.insert(importNameKey(m_currentFinalName), id);
        m_recipes.insert(importNameKey(m_currentFinalName),
                         {id, m_currentFinalName});
        m_result.recipeIds.append(id);
        m_entries.append({source.sourceIndex, id, m_currentFinalName,
                          false, std::move(proto)});
        ++m_recipeIndex;
        prepareNextRecipe();
    }, Qt::SingleShotConnection);
}

void ImportGrpcExecutor::persistSecondPass()
{
    if (m_stopped)
        return;
    if (m_secondPassIndex >= m_entries.size()) {
        m_mediaEntryIndex = 0;
        beginNextMediaEntry();
        return;
    }
    auto &entry = m_entries[m_secondPassIndex];
    const auto &source = m_plan.prepared->recipes.at(entry.sourceIndex);
    entry.proto = buildRecipe(source, entry.finalName, true);
    entry.proto.setId_proto(entry.recipeId);
    emit progress(tr("Resolving recipe links for %1...").arg(entry.finalName));
    auto reply = m_client->UpdateRecipe(entry.proto);
    auto *pointer = reply.get();
    connect(pointer, &QGrpcCallReply::finished, pointer,
            [this, reply = std::move(reply)](const QGrpcStatus &status) {
        if (!status.isOk()) {
            fail(statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::UpdateRecipeResponse>();
        if (!response || response->hasError() || !response->hasSuccess()
            || !response->success()) {
            fail(response && response->hasError()
                     ? response->error() : tr("Sub-recipe linking failed."));
            return;
        }
        ++m_secondPassIndex;
        persistSecondPass();
    }, Qt::SingleShotConnection);
}

void ImportGrpcExecutor::beginNextMediaEntry()
{
    if (m_stopped)
        return;
    if (m_mediaEntryIndex >= m_entries.size()) {
        finishSuccessfully();
        return;
    }
    auto &entry = m_entries[m_mediaEntryIndex];
    const auto &source = m_plan.prepared->recipes.at(entry.sourceIndex);
    entry.uploadedMedia.clear();
    entry.firstUploadedPhoto = 0;
    m_mediaIndex = 0;
    if (source.media.isEmpty()
        || (entry.updated && m_plan.mediaPolicy == ImportMediaPolicy::Skip)) {
        ++m_mediaEntryIndex;
        beginNextMediaEntry();
        return;
    }
    emit progress(tr("Importing media for %1...").arg(entry.finalName));
    if (entry.updated && m_plan.mediaPolicy == ImportMediaPolicy::Replace)
        loadPhotosForReplacement();
    else
        uploadNextMedia();
}

void ImportGrpcExecutor::loadPhotosForReplacement()
{
    const auto &entry = m_entries.at(m_mediaEntryIndex);
    recipe::GetRecipeRequest request;
    request.setId_proto(entry.recipeId);
    auto reply = m_client->GetRecipe(request);
    auto *pointer = reply.get();
    connect(pointer, &QGrpcCallReply::finished, pointer,
            [this, reply = std::move(reply)](const QGrpcStatus &status) {
        m_photosToDelete.clear();
        if (!status.isOk()) {
            warn(tr("Could not load existing media for '%1': %2")
                     .arg(m_entries.at(m_mediaEntryIndex).finalName,
                          statusMessage(status)));
            uploadNextMedia();
            return;
        }
        const auto response = reply->read<recipe::GetRecipeResponse>();
        if (!response || response->hasError() || !response->hasRecipe()) {
            warn(tr("Could not load existing media for '%1'.")
                     .arg(m_entries.at(m_mediaEntryIndex).finalName));
            uploadNextMedia();
            return;
        }
        for (const auto &photo : response->recipe().photos()) {
            if (photo.id_proto() > 0)
                m_photosToDelete.append(photo.id_proto());
        }
        deleteNextPhoto();
    }, Qt::SingleShotConnection);
}

void ImportGrpcExecutor::deleteNextPhoto()
{
    if (m_photosToDelete.isEmpty()) {
        uploadNextMedia();
        return;
    }
    const qint64 photoId = m_photosToDelete.takeFirst();
    recipe::DeletePhotoRequest request;
    request.setPhotoId(photoId);
    auto reply = m_client->DeletePhoto(request);
    auto *pointer = reply.get();
    connect(pointer, &QGrpcCallReply::finished, pointer,
            [this, photoId, reply = std::move(reply)](const QGrpcStatus &status) {
        const auto response = status.isOk()
            ? reply->read<recipe::DeletePhotoResponse>() : std::nullopt;
        if (!status.isOk() || !response || response->hasError()
            || !response->hasSuccess() || !response->success()) {
            const QString reason = !status.isOk() ? statusMessage(status)
                : response && response->hasError() ? response->error()
                : tr("photo deletion failed");
            warn(tr("Could not delete photo %1 for '%2': %3")
                     .arg(photoId)
                     .arg(m_entries.at(m_mediaEntryIndex).finalName, reason));
        }
        deleteNextPhoto();
    }, Qt::SingleShotConnection);
}

void ImportGrpcExecutor::uploadNextMedia()
{
    auto &entry = m_entries[m_mediaEntryIndex];
    const auto &source = m_plan.prepared->recipes.at(entry.sourceIndex);
    while (m_mediaIndex < source.media.size()
           && source.media.at(m_mediaIndex).type.compare(
                  QStringLiteral("image"), Qt::CaseInsensitive) != 0) {
        ++m_mediaIndex;
    }
    if (m_mediaIndex >= source.media.size()) {
        setPrimaryPhoto();
        return;
    }

    const int mediaIndex = m_mediaIndex++;
    const auto &media = source.media.at(mediaIndex);
    const QString path = resolveImportMediaPath(source, media.file);
    QFile file(path);
    if (path.isEmpty() || !file.open(QIODevice::ReadOnly)) {
        warn(tr("Media file not found: %1").arg(media.file));
        uploadNextMedia();
        return;
    }
    const QByteArray bytes = file.readAll();
    if (bytes.isEmpty()) {
        warn(tr("Media file is empty: %1").arg(media.file));
        uploadNextMedia();
        return;
    }

    constexpr qsizetype chunkSize = 256 * 1024;
    const int chunkCount = static_cast<int>((bytes.size() + chunkSize - 1) / chunkSize);
    const auto makeChunk = [&](int index) {
        recipe::PhotoUploadChunk chunk;
        chunk.setRecipeId(entry.recipeId);
        chunk.setOriginalFilename(QFileInfo(path).fileName());
        chunk.setChunkData(bytes.mid(index * chunkSize, chunkSize));
        chunk.setChunkIndex(index);
        chunk.setIsFinalChunk(index == chunkCount - 1);
        if (!media.description.isEmpty())
            chunk.setDescription(media.description);
        return chunk;
    };

    auto stream = m_client->UploadPhoto(makeChunk(0));
    auto *pointer = stream.get();
    connect(pointer, &QGrpcClientStream::finished, pointer,
            [this, mediaIndex, mediaFile = media.file,
             stream = std::move(stream)](const QGrpcStatus &status) {
        if (!status.isOk()) {
            warn(tr("Could not upload '%1' for '%2': %3")
                     .arg(mediaFile,
                          m_entries.at(m_mediaEntryIndex).finalName,
                          statusMessage(status)));
            uploadNextMedia();
            return;
        }
        const auto response = stream->read<recipe::PhotoUploadResponse>();
        if (!response || response->hasError() || !response->hasPhoto()
            || response->photo().id_proto() <= 0) {
            warn(tr("Could not upload '%1' for '%2': %3")
                     .arg(mediaFile,
                          m_entries.at(m_mediaEntryIndex).finalName,
                          response && response->hasError()
                              ? response->error() : tr("empty upload response")));
            uploadNextMedia();
            return;
        }
        const qint64 photoId = response->photo().id_proto();
        auto &entry = m_entries[m_mediaEntryIndex];
        if (entry.firstUploadedPhoto <= 0)
            entry.firstUploadedPhoto = photoId;
        entry.uploadedMedia.append({mediaIndex, photoId});
        ++m_result.uploadedPhotos;
        uploadNextMedia();
    }, Qt::SingleShotConnection);
    for (int index = 1; index < chunkCount; ++index)
        pointer->writeMessage(makeChunk(index));
    pointer->writesDone();
}

void ImportGrpcExecutor::setPrimaryPhoto()
{
    const auto &entry = m_entries.at(m_mediaEntryIndex);
    if (entry.firstUploadedPhoto <= 0
        || (entry.updated && m_plan.mediaPolicy != ImportMediaPolicy::Replace)) {
        linkUploadedMedia();
        return;
    }
    recipe::SetPrimaryPhotoRequest request;
    request.setRecipeId(entry.recipeId);
    request.setPhotoId(entry.firstUploadedPhoto);
    auto reply = m_client->SetPrimaryPhoto(request);
    auto *pointer = reply.get();
    connect(pointer, &QGrpcCallReply::finished, pointer,
            [this, reply = std::move(reply)](const QGrpcStatus &status) {
        const auto response = status.isOk()
            ? reply->read<recipe::SetPrimaryPhotoResponse>() : std::nullopt;
        if (!status.isOk() || !response || response->hasError()
            || !response->hasSuccess() || !response->success()) {
            warn(tr("Could not set the primary photo for '%1'.")
                     .arg(m_entries.at(m_mediaEntryIndex).finalName));
        }
        linkUploadedMedia();
    }, Qt::SingleShotConnection);
}

void ImportGrpcExecutor::linkUploadedMedia()
{
    auto &entry = m_entries[m_mediaEntryIndex];
    if (entry.uploadedMedia.isEmpty()) {
        finishMediaEntry();
        return;
    }
    auto importData = entry.proto.importData();
    auto originalMedia = importData.originalMedia();
    for (const auto &[index, photoId] : entry.uploadedMedia) {
        if (index >= 0 && index < originalMedia.size())
            originalMedia[index].setImportedPhotoId(photoId);
    }
    importData.setOriginalMedia(std::move(originalMedia));
    entry.proto.setImportData(std::move(importData));
    auto reply = m_client->UpdateRecipe(entry.proto);
    auto *pointer = reply.get();
    connect(pointer, &QGrpcCallReply::finished, pointer,
            [this, reply = std::move(reply)](const QGrpcStatus &status) {
        const auto response = status.isOk()
            ? reply->read<recipe::UpdateRecipeResponse>() : std::nullopt;
        if (!status.isOk() || !response || response->hasError()
            || !response->hasSuccess() || !response->success()) {
            warn(tr("Could not link uploaded photos to original media for '%1'.")
                     .arg(m_entries.at(m_mediaEntryIndex).finalName));
        }
        finishMediaEntry();
    }, Qt::SingleShotConnection);
}

void ImportGrpcExecutor::finishMediaEntry()
{
    ++m_mediaEntryIndex;
    beginNextMediaEntry();
}

void ImportGrpcExecutor::finishSuccessfully()
{
    if (m_stopped)
        return;
    m_stopped = true;
    emit finished(m_result);
    deleteLater();
}

void ImportGrpcExecutor::fail(const QString &message)
{
    if (m_stopped)
        return;
    m_stopped = true;
    emit failed(message);
    deleteLater();
}

void ImportGrpcExecutor::warn(const QString &message)
{
    m_result.warnings.append(message);
}

recipe::Recipe ImportGrpcExecutor::buildRecipe(const ImportRecipeData &source,
                                               const QString &finalName,
                                               bool resolveSubRecipes) const
{
    recipe::Recipe result;
    result.setName(finalName);
    if (source.hasDescription)
        result.setDescription(source.description);
    if (source.hasPrepTime)
        result.setPrepTimeMinutes(source.prepTimeMinutes);
    if (source.hasBakeTime)
        result.setBakeTimeMinutes(source.bakeTimeMinutes);
    if (source.hasBakeTemperature)
        result.setBakeTemperature(source.bakeTemperature);
    if (source.hasServings)
        result.setServings(source.servings);
    const QStringList categories = source.effectiveCategories();
    if (!source.legacyCategory.trimmed().isEmpty())
        result.setCategory(source.legacyCategory);
    else if (!categories.isEmpty())
        result.setCategory(categories.first());
    if (source.hasDifficulty)
        result.setDifficulty(source.difficulty);
    result.setTags(source.legacyTags.isEmpty() ? source.effectiveTags()
                                               : source.legacyTags);
    if (source.hasYieldDescription)
        result.setYieldDescription(source.yieldDescription);

    QList<recipe::TaxonomyNode> categoryNodes;
    for (const QString &name : categories) {
        const auto found = m_categories.constFind(importNameKey(name));
        if (found != m_categories.cend())
            categoryNodes.append(taxonomyProto(found.value()));
    }
    result.setCategories(std::move(categoryNodes));
    QList<recipe::TaxonomyNode> tagNodes;
    for (const QString &name : source.effectiveTags()) {
        const auto found = m_tags.constFind(importNameKey(name));
        if (found != m_tags.cend())
            tagNodes.append(taxonomyProto(found.value()));
    }
    result.setTaxonomyTags(std::move(tagNodes));

    QList<recipe::IngredientSet> sets;
    for (const auto &sourceSet : source.ingredientSets) {
        recipe::IngredientSet set;
        if (!sourceSet.name.isEmpty())
            set.setName(sourceSet.name);
        QList<recipe::Ingredient> ingredients;
        for (const auto &sourceIngredient : sourceSet.ingredients) {
            recipe::Ingredient ingredient;
            ingredient.setName(sourceIngredient.name);
            const QString masterName = sourceIngredient.hasMasterIngredient
                && !sourceIngredient.masterIngredient.name.trimmed().isEmpty()
                ? sourceIngredient.masterIngredient.name : sourceIngredient.name;
            const auto master = m_masters.constFind(importNameKey(masterName));
            if (master != m_masters.cend())
                ingredient.setMasterIngredientId(master.value());
            const QString originalUnit = !sourceIngredient.unitAbbreviation.trimmed().isEmpty()
                ? sourceIngredient.unitAbbreviation : sourceIngredient.unit;
            const ImportUnitRule normalized = m_plan.prepared->unitMapping.normalize(originalUnit);
            ingredient.setQuantity(sourceIngredient.quantity * normalized.multiplier);
            const auto unit = m_units.constFind(importUnitKey(normalized.abbreviation));
            ingredient.setUnit(unit != m_units.cend()
                                   ? unit->abbreviation : normalized.abbreviation);
            if (unit != m_units.cend() && unit->id > 0)
                ingredient.setUnitId(unit->id);
            if (!sourceIngredient.notes.isEmpty())
                ingredient.setNotes(sourceIngredient.notes);
            if (sourceIngredient.isSubRecipe)
                ingredient.setIsSubRecipe(true);
            if (sourceIngredient.hasSubRecipeServings)
                ingredient.setSubRecipeServings(sourceIngredient.subRecipeServings);

            QString resolvedName;
            qint64 resolvedId = 0;
            if (resolveSubRecipes) {
                const QStringList candidates{
                    sourceIngredient.subRecipeReference,
                    sourceIngredient.subRecipeName,
                    sourceIngredient.name,
                };
                for (const QString &candidate : candidates) {
                    if (candidate.trimmed().isEmpty())
                        continue;
                    const QString key = importNameKey(candidate);
                    const auto imported = m_importedIds.constFind(key);
                    if (imported != m_importedIds.cend()) {
                        resolvedId = imported.value();
                        resolvedName = m_recipes.value(key, {0, candidate}).second;
                        break;
                    }
                    const auto existing = m_recipes.constFind(key);
                    if (existing != m_recipes.cend()) {
                        resolvedId = existing->first;
                        resolvedName = existing->second;
                        break;
                    }
                }
            }
            if (resolvedId > 0)
                ingredient.setSubRecipeId(resolvedId);
            if (!resolvedName.isEmpty())
                ingredient.setSubRecipeName(resolvedName);
            else if (!sourceIngredient.subRecipeName.isEmpty())
                ingredient.setSubRecipeName(sourceIngredient.subRecipeName);
            else if (!sourceIngredient.subRecipeReference.isEmpty())
                ingredient.setSubRecipeName(sourceIngredient.subRecipeReference);
            ingredients.append(std::move(ingredient));
        }
        set.setIngredients(std::move(ingredients));
        sets.append(std::move(set));
    }
    result.setIngredientSets(std::move(sets));

    QList<recipe::Instruction> instructions;
    for (int index = 0; index < source.instructions.size(); ++index) {
        const auto &sourceInstruction = source.instructions.at(index);
        recipe::Instruction instruction;
        instruction.setStepNumber(sourceInstruction.hasStepNumber
                                      ? sourceInstruction.stepNumber : index + 1);
        instruction.setDescription(sourceInstruction.description);
        if (sourceInstruction.hasDuration)
            instruction.setDurationMinutes(sourceInstruction.durationMinutes);
        instructions.append(std::move(instruction));
    }
    result.setInstructions(std::move(instructions));
    result.setImportData(buildImportData(source));
    return result;
}

recipe::RecipeImportData ImportGrpcExecutor::buildImportData(
    const ImportRecipeData &source) const
{
    QJsonArray sources;
    for (const auto &item : source.sources) {
        QJsonObject object{{QStringLiteral("type"), item.type}};
        if (!item.file.isEmpty()) object.insert(QStringLiteral("file"), item.file);
        if (!item.url.isEmpty()) object.insert(QStringLiteral("url"), item.url);
        if (!item.title.isEmpty()) object.insert(QStringLiteral("title"), item.title);
        sources.append(object);
    }
    QJsonArray media;
    QList<recipe::OriginalMediaReference> originalMedia;
    for (const auto &item : source.media) {
        QJsonObject object{{QStringLiteral("type"), item.type},
                           {QStringLiteral("file"), item.file}};
        if (!item.description.isEmpty())
            object.insert(QStringLiteral("description"), item.description);
        media.append(object);
        recipe::OriginalMediaReference original;
        original.setMediaType(item.type);
        original.setSourcePath(item.file);
        if (!item.description.isEmpty())
            original.setDescription(item.description);
        originalMedia.append(std::move(original));
    }
    QJsonArray referenceKeys;
    for (const QString &key : source.referenceKeys())
        referenceKeys.append(key);
    const QJsonObject metadata{
        {QStringLiteral("schema"), QStringLiteral("unified-json-import-v1")},
        {QStringLiteral("import_file"), source.sourceLabel},
        {QStringLiteral("sources"), sources},
        {QStringLiteral("media"), media},
        {QStringLiteral("reference_keys"), referenceKeys},
    };
    recipe::RecipeImportData result;
    result.setMetadataJson(QString::fromUtf8(
        QJsonDocument(metadata).toJson(QJsonDocument::Compact)));
    result.setOriginalMedia(std::move(originalMedia));
    return result;
}

recipe::TaxonomyNode ImportGrpcExecutor::taxonomyProto(
    const TaxonomyNodeData &source) const
{
    recipe::TaxonomyNode result;
    if (source.id > 0)
        result.setId_proto(source.id);
    result.setTaxonomyType(taxonomyType(source.kind));
    result.setName(source.name);
    if (source.parentId)
        result.setParentId(*source.parentId);
    result.setSortOrder(source.sortOrder);
    return result;
}

QHash<QString, TaxonomyNodeData> &ImportGrpcExecutor::taxonomyCache(
    TaxonomyKind kind)
{
    if (kind == TaxonomyKind::Tag)
        return m_tags;
    if (kind == TaxonomyKind::Ingredient)
        return m_ingredientTaxonomies;
    return m_categories;
}

const QHash<QString, TaxonomyNodeData> &ImportGrpcExecutor::taxonomyCache(
    TaxonomyKind kind) const
{
    if (kind == TaxonomyKind::Tag)
        return m_tags;
    if (kind == TaxonomyKind::Ingredient)
        return m_ingredientTaxonomies;
    return m_categories;
}

QString ImportGrpcExecutor::uniqueName(const QString &requested) const
{
    const QString base = requested.trimmed().isEmpty()
        ? tr("Imported recipe") : requested.trimmed();
    if (!m_recipes.contains(importNameKey(base)))
        return base;
    for (int index = 1; index < std::numeric_limits<int>::max(); ++index) {
        const QString candidate = QStringLiteral("%1 (%2)").arg(base).arg(index);
        if (!m_recipes.contains(importNameKey(candidate)))
            return candidate;
    }
    return base;
}

QString ImportGrpcExecutor::statusMessage(const QGrpcStatus &status) const
{
    return status.message().isEmpty()
        ? tr("gRPC request failed with status %1.").arg(static_cast<int>(status.code()))
        : status.message();
}
