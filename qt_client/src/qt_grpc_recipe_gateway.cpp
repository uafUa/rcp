// SPDX-License-Identifier: GPL-3.0-only

#include "qt_grpc_recipe_gateway.h"

#include "import_grpc_executor.h"
#include "recipe.qpb.h"

#include <QtGrpc/QGrpcCallOptions>
#include <QtGrpc/QGrpcChannelOptions>
#include <QtGrpc/QGrpcHttp2Channel>
#include <QtGrpc/QGrpcStatus>

#include <QMetaObject>
#include <QHash>

#include <chrono>
#include <memory>

namespace {
constexpr int thumbnailCacheBytes = 16 * 1024 * 1024;
constexpr int fullPhotoCacheBytes = 32 * 1024 * 1024;
constexpr qsizetype maximumThumbnailBytes = 8 * 1024 * 1024;
constexpr qsizetype maximumFullPhotoBytes = 32 * 1024 * 1024;

QList<RecipeIngredientData> mapIngredients(
    const QList<recipe::IngredientSet> &sets)
{
    QList<RecipeIngredientData> result;
    for (const auto &set : sets) {
        const QString section = set.hasName() ? set.name() : QString();
        bool first = true;
        for (const auto &source : set.ingredients()) {
            RecipeIngredientData ingredient;
            ingredient.section = section;
            ingredient.showSection = first && !section.isEmpty();
            ingredient.name = source.name();
            ingredient.quantity = source.quantity();
            ingredient.unit = source.unit();
            ingredient.notes = source.hasNotes() ? source.notes() : QString();
            ingredient.isSubRecipe = source.hasIsSubRecipe() && source.isSubRecipe();
            ingredient.subRecipeId = source.hasSubRecipeId()
                ? static_cast<qint64>(source.subRecipeId()) : 0;
            ingredient.subRecipeName = source.hasSubRecipeName()
                ? source.subRecipeName() : QString();
            ingredient.id = source.hasId_proto()
                ? static_cast<qint64>(source.id_proto()) : 0;
            result.append(std::move(ingredient));
            first = false;
        }
    }
    return result;
}

RecipeDetailData mapRecipeDetail(const recipe::RecipeWithDetails &details)
{
    RecipeDetailData result;
    if (!details.hasRecipe())
        return result;

    const auto &source = details.recipe();
    result.id = source.hasId_proto() ? static_cast<qint64>(source.id_proto()) : 0;
    result.name = source.name();
    result.description = source.hasDescription() ? source.description() : QString();
    result.category = source.hasCategory() ? source.category() : QString();
    result.difficulty = source.hasDifficulty() ? source.difficulty() : QString();
    result.tags = source.tags();
    result.prepTimeMinutes = source.hasPrepTimeMinutes()
        ? static_cast<int>(source.prepTimeMinutes()) : 0;
    result.bakeTimeMinutes = source.hasBakeTimeMinutes()
        ? static_cast<int>(source.bakeTimeMinutes()) : 0;
    result.bakeTemperature = source.hasBakeTemperature()
        ? static_cast<int>(source.bakeTemperature()) : 0;
    result.servings = source.hasServings() ? static_cast<int>(source.servings()) : 0;
    result.yieldDescription = source.hasYieldDescription()
        ? source.yieldDescription() : QString();
    result.originalFormId = source.hasOriginalFormId()
        ? static_cast<qint64>(source.originalFormId()) : 0;
    result.primaryPhotoId = source.hasPrimaryPhotoId()
        ? static_cast<qint64>(source.primaryPhotoId()) : 0;
    if (result.primaryPhotoId <= 0) {
        for (const auto &photo : details.photos()) {
            if (photo.isPrimary()) {
                result.primaryPhotoId = static_cast<qint64>(photo.id_proto());
                break;
            }
        }
    }
    result.ingredients = mapIngredients(source.ingredientSets());
    for (const auto &sourceInstruction : source.instructions()) {
        RecipeInstructionData instruction;
        instruction.stepNumber = static_cast<int>(sourceInstruction.stepNumber());
        instruction.description = sourceInstruction.description();
        instruction.durationMinutes = sourceInstruction.hasDurationMinutes()
            ? static_cast<int>(sourceInstruction.durationMinutes()) : 0;
        result.instructions.append(std::move(instruction));
    }
    if (source.hasImportData()) {
        const auto &importData = source.importData();
        result.importMetadataJson = importData.hasMetadataJson()
            ? importData.metadataJson() : QString();
        for (const auto &sourceMedia : importData.originalMedia()) {
            OriginalMediaData media;
            media.id = sourceMedia.hasId_proto()
                ? static_cast<qint64>(sourceMedia.id_proto()) : 0;
            media.mediaType = sourceMedia.mediaType();
            media.sourcePath = sourceMedia.hasSourcePath()
                ? sourceMedia.sourcePath() : QString();
            media.sourceUrl = sourceMedia.hasSourceUrl()
                ? sourceMedia.sourceUrl() : QString();
            media.sourceTitle = sourceMedia.hasSourceTitle()
                ? sourceMedia.sourceTitle() : QString();
            media.description = sourceMedia.hasDescription()
                ? sourceMedia.description() : QString();
            media.importedPhotoId = sourceMedia.hasImportedPhotoId()
                ? static_cast<qint64>(sourceMedia.importedPhotoId()) : 0;
            result.originalMedia.append(std::move(media));
        }
    }
    return result;
}

ScaledRecipeData mapScaledRecipe(const recipe::ScaledRecipe &source)
{
    ScaledRecipeData result;
    result.scalingFactor = source.scalingFactor();
    result.ingredients = mapIngredients(source.scaledIngredientSets());
    if (source.hasOriginalRecipe()) {
        const auto originals = mapIngredients(source.originalRecipe().ingredientSets());
        QHash<qint64, double> originalById;
        for (const auto &ingredient : originals) {
            if (ingredient.id > 0)
                originalById.insert(ingredient.id, ingredient.quantity);
        }
        for (qsizetype index = 0; index < result.ingredients.size(); ++index) {
            auto &ingredient = result.ingredients[index];
            if (ingredient.id > 0 && originalById.contains(ingredient.id)) {
                ingredient.originalQuantity = originalById.value(ingredient.id);
                ingredient.hasOriginalQuantity = true;
            } else if (index < originals.size()) {
                // Older servers may omit IDs in scaled rows but retain ordering.
                ingredient.originalQuantity = originals.at(index).quantity;
                ingredient.hasOriginalQuantity = true;
            }
        }
    }
    if (source.hasBakingAdjustments()) {
        const auto &adjustments = source.bakingAdjustments();
        result.adjustedBakeTimeMinutes = adjustments.hasAdjustedBakeTimeMinutes()
            ? static_cast<int>(adjustments.adjustedBakeTimeMinutes()) : 0;
        result.adjustedTemperature = adjustments.hasAdjustedTemperature()
            ? static_cast<int>(adjustments.adjustedTemperature()) : 0;
        result.adjustmentNotes = adjustments.notes();
    }
    result.warnings = source.warnings();
    return result;
}

QString physicalEntityName(recipe::PhysicalEntityGadget::PhysicalEntity entity)
{
    using Entity = recipe::PhysicalEntityGadget::PhysicalEntity;
    switch (entity) {
    case Entity::PHYSICAL_ENTITY_WEIGHT:
        return QObject::tr("Weight");
    case Entity::PHYSICAL_ENTITY_VOLUME:
        return QObject::tr("Volume");
    case Entity::PHYSICAL_ENTITY_COUNT:
        return QObject::tr("Count");
    case Entity::PHYSICAL_ENTITY_LENGTH:
        return QObject::tr("Length");
    case Entity::PHYSICAL_ENTITY_TEMPERATURE:
        return QObject::tr("Temperature");
    default:
        return QObject::tr("Other");
    }
}

recipe::TaxonomyTypeGadget::TaxonomyType protoTaxonomyKind(TaxonomyKind kind)
{
    using Type = recipe::TaxonomyTypeGadget::TaxonomyType;
    switch (kind) {
    case TaxonomyKind::Ingredient:
        return Type::TAXONOMY_TYPE_INGREDIENT;
    case TaxonomyKind::Tag:
        return Type::TAXONOMY_TYPE_TAG;
    case TaxonomyKind::Category:
    default:
        return Type::TAXONOMY_TYPE_CATEGORY;
    }
}

TaxonomyNodeData mapTaxonomyNode(const recipe::TaxonomyNode &source,
                                 TaxonomyKind kind)
{
    TaxonomyNodeData node;
    node.id = source.hasId_proto()
        ? static_cast<qint64>(source.id_proto()) : 0;
    node.kind = kind;
    node.name = source.name();
    if (source.hasParentId())
        node.parentId = static_cast<qint64>(source.parentId());
    node.description = source.hasDescription() ? source.description() : QString();
    node.icon = source.hasIcon() ? source.icon() : QString();
    node.color = source.hasColor() ? source.color() : QString();
    node.sortOrder = static_cast<int>(source.sortOrder());
    node.fullPath = source.hasFullPath() ? source.fullPath() : QString();
    node.directRecipeCount = source.hasDirectRecipeCount()
        ? static_cast<int>(source.directRecipeCount()) : 0;
    node.totalRecipeCount = source.hasTotalRecipeCount()
        ? static_cast<int>(source.totalRecipeCount()) : 0;
    for (const auto &child : source.children())
        node.children.append(mapTaxonomyNode(child, kind));
    return node;
}

recipe::TaxonomyNode protoTaxonomyNode(const TaxonomyNodeData &source)
{
    recipe::TaxonomyNode node;
    if (source.id > 0)
        node.setId_proto(source.id);
    node.setTaxonomyType(protoTaxonomyKind(source.kind));
    node.setName(source.name);
    if (source.parentId)
        node.setParentId(*source.parentId);
    if (!source.description.isEmpty())
        node.setDescription(source.description);
    if (!source.icon.isEmpty())
        node.setIcon(source.icon);
    if (!source.color.isEmpty())
        node.setColor(source.color);
    node.setSortOrder(source.sortOrder);
    return node;
}
}

QtGrpcRecipeGateway::QtGrpcRecipeGateway(QObject *parent)
    : RecipeGateway(parent)
{
    m_thumbnailCache.setMaxCost(thumbnailCacheBytes);
    m_fullPhotoCache.setMaxCost(fullPhotoCacheBytes);
}

void QtGrpcRecipeGateway::setEndpoint(const QUrl &endpoint)
{
    QGrpcChannelOptions options;
    options.setDeadlineTimeout(std::chrono::seconds(15));
    m_client.attachChannel(std::make_shared<QGrpcHttp2Channel>(endpoint, options));
    ++m_listGeneration;
    ++m_detailGeneration;
    ++m_scaleGeneration;
    ++m_ingredientGeneration;
    ++m_formGeneration;
    ++m_unitGeneration;
    ++m_shoppingGeneration;
    ++m_taxonomyGeneration;
    ++m_taxonomyMutationGeneration;
}

void QtGrpcRecipeGateway::loadRecipes()
{
    const quint64 generation = ++m_listGeneration;
    recipe::ListRecipesRequest request;
    request.setLimit(500);
    request.setOffset(0);

    auto reply = m_client.ListRecipes(request);
    auto *replyPointer = reply.get();
    connect(
        replyPointer, &QGrpcCallReply::finished, replyPointer,
        [this, generation, reply = std::move(reply)](const QGrpcStatus &status) {
            if (generation != m_listGeneration)
                return;
            if (!status.isOk()) {
                emit recipesFailed(statusMessage(status));
                return;
            }

            const auto response = reply->read<recipe::ListRecipesResponse>();
            if (!response) {
                emit recipesFailed(tr("The server returned an unreadable recipe list."));
                return;
            }
            if (response->hasError()) {
                emit recipesFailed(response->error());
                return;
            }
            if (!response->hasRecipes()) {
                emit recipesFailed(tr("The server returned an empty recipe-list result."));
                return;
            }

            QList<RecipeSummaryData> recipes;
            recipes.reserve(response->recipes().recipes().size());
            for (const auto &source : response->recipes().recipes()) {
                RecipeSummaryData item;
                item.id = source.id_proto();
                item.name = source.name();
                item.category = source.hasCategory() ? source.category() : QString();
                item.difficulty = source.hasDifficulty() ? source.difficulty() : QString();
                item.tags = source.tags();
                item.totalTimeMinutes = source.hasTotalTimeMinutes()
                    ? static_cast<int>(source.totalTimeMinutes()) : 0;
                item.servings = source.hasServings()
                    ? static_cast<int>(source.servings()) : 0;
                item.primaryPhotoId = source.hasPrimaryPhotoId()
                    ? static_cast<qint64>(source.primaryPhotoId()) : 0;
                recipes.append(std::move(item));
            }
            emit recipesLoaded(recipes);
        },
        Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::loadRecipe(qint64 recipeId)
{
    const quint64 generation = ++m_detailGeneration;
    recipe::GetRecipeRequest request;
    request.setId_proto(recipeId);

    auto reply = m_client.GetRecipe(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, recipeId, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_detailGeneration)
            return;
        if (!status.isOk()) {
            emit recipeFailed(recipeId, statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::GetRecipeResponse>();
        if (!response) {
            emit recipeFailed(recipeId, tr("The server returned unreadable recipe details."));
            return;
        }
        if (response->hasError()) {
            emit recipeFailed(recipeId, response->error());
            return;
        }
        if (!response->hasRecipe() || !response->recipe().hasRecipe()) {
            emit recipeFailed(recipeId, tr("The recipe-detail result was empty."));
            return;
        }
        emit recipeLoaded(recipeId, mapRecipeDetail(response->recipe()));
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::loadMasterIngredients()
{
    const quint64 generation = ++m_ingredientGeneration;
    recipe::ListMasterIngredientsRequest request;
    auto reply = m_client.ListMasterIngredients(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_ingredientGeneration)
            return;
        if (!status.isOk()) {
            emit masterIngredientsFailed(statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::ListMasterIngredientsResponse>();
        if (!response) {
            emit masterIngredientsFailed(
                tr("The server returned an unreadable ingredient list."));
            return;
        }
        if (response->hasError()) {
            emit masterIngredientsFailed(response->error());
            return;
        }
        if (!response->hasIngredients()) {
            emit masterIngredientsFailed(tr("The ingredient result was empty."));
            return;
        }

        QList<MasterIngredientData> ingredients;
        ingredients.reserve(response->ingredients().ingredients().size());
        for (const auto &source : response->ingredients().ingredients()) {
            MasterIngredientData ingredient;
            ingredient.id = source.hasId_proto()
                ? static_cast<qint64>(source.id_proto()) : 0;
            ingredient.name = source.name();
            ingredient.category = source.hasCategory()
                ? source.category() : QString();
            ingredient.densityGMl = source.hasDensityGMl()
                ? source.densityGMl() : 0.0;
            ingredient.proteinContent = source.hasProteinContent()
                ? source.proteinContent() : 0.0;
            ingredient.fatContent = source.hasFatContent()
                ? source.fatContent() : 0.0;
            ingredient.moistureContent = source.hasMoistureContent()
                ? source.moistureContent() : 0.0;
            ingredient.glutenLevel = source.hasGlutenLevel()
                ? source.glutenLevel() : QString();
            ingredient.commonUnits = source.commonUnits();
            for (const auto &substitution : source.substitutions())
                ingredient.substitutions.append(substitution.ingredientName());
            for (const auto &taxonomy : source.ingredientTaxonomies())
                ingredient.taxonomyNames.append(taxonomy.name());
            ingredients.append(std::move(ingredient));
        }
        emit masterIngredientsLoaded(ingredients);
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::loadBakingForms()
{
    const quint64 generation = ++m_formGeneration;
    recipe::ListBakingFormsRequest request;
    auto reply = m_client.ListBakingForms(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, generation, reply = std::move(reply)](const QGrpcStatus &status) {
        if (generation != m_formGeneration)
            return;
        if (!status.isOk()) {
            emit bakingFormsFailed(statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::ListBakingFormsResponse>();
        if (!response) {
            emit bakingFormsFailed(tr("The server returned an unreadable baking-form list."));
            return;
        }
        if (response->hasError()) {
            emit bakingFormsFailed(response->error());
            return;
        }
        if (!response->hasForms()) {
            emit bakingFormsFailed(tr("The baking-form result was empty."));
            return;
        }

        QList<BakingFormData> forms;
        forms.reserve(response->forms().forms().size());
        for (const auto &source : response->forms().forms()) {
            BakingFormData form;
            form.id = source.hasId_proto() ? static_cast<qint64>(source.id_proto()) : 0;
            form.name = source.name();
            form.shape = source.shape();
            form.volumeMl = source.volumeMl();
            form.surfaceAreaCm2 = source.surfaceAreaCm2();
            form.hasDiameter = source.hasDiameterCm();
            form.diameterCm = form.hasDiameter ? source.diameterCm() : 0.0;
            form.hasLength = source.hasLengthCm();
            form.lengthCm = form.hasLength ? source.lengthCm() : 0.0;
            form.hasWidth = source.hasWidthCm();
            form.widthCm = form.hasWidth ? source.widthCm() : 0.0;
            form.hasHeight = source.hasHeightCm();
            form.heightCm = form.hasHeight ? source.heightCm() : 0.0;
            form.isStandard = source.isStandard();
            forms.append(std::move(form));
        }
        emit bakingFormsLoaded(forms);
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::loadMeasurementUnits()
{
    const quint64 generation = ++m_unitGeneration;
    recipe::ListMeasurementUnitsRequest request;
    auto reply = m_client.ListMeasurementUnits(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_unitGeneration)
            return;
        if (!status.isOk()) {
            emit measurementUnitsFailed(statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::ListMeasurementUnitsResponse>();
        if (!response) {
            emit measurementUnitsFailed(
                tr("The server returned an unreadable measurement-unit list."));
            return;
        }
        if (response->hasError()) {
            emit measurementUnitsFailed(response->error());
            return;
        }
        if (!response->hasUnits()) {
            emit measurementUnitsFailed(
                tr("The measurement-unit result was empty."));
            return;
        }

        QList<MeasurementUnitData> units;
        units.reserve(response->units().units().size());
        for (const auto &source : response->units().units()) {
            MeasurementUnitData unit;
            unit.id = source.hasId_proto()
                ? static_cast<qint64>(source.id_proto()) : 0;
            unit.name = source.name();
            unit.abbreviation = source.abbreviation();
            unit.physicalEntity = physicalEntityName(source.physicalEntity());
            unit.toBaseFactor = source.toBaseFactor();
            unit.description = source.hasDescription()
                ? source.description() : QString();
            unit.isBaseUnit = source.isBaseUnit();
            units.append(std::move(unit));
        }
        emit measurementUnitsLoaded(units);
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::generateShoppingList(
    const QList<ShoppingRecipeRequestData> &recipes,
    const QString &listName)
{
    const quint64 generation = ++m_shoppingGeneration;
    recipe::ShoppingListRequest request;
    request.setListName(listName);
    QList<recipe::ShoppingListRecipeItem> requestItems;
    requestItems.reserve(recipes.size());
    for (const auto &source : recipes) {
        recipe::ShoppingListRecipeItem item;
        item.setRecipeId(source.recipeId);
        item.setQuantity(source.quantity);
        if (source.targetFormId > 0)
            item.setTargetFormId(source.targetFormId);
        requestItems.append(std::move(item));
    }
    request.setRecipes(std::move(requestItems));

    auto reply = m_client.GenerateShoppingList(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_shoppingGeneration)
            return;
        if (!status.isOk()) {
            emit shoppingListFailed(statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::ShoppingListResponse>();
        if (!response) {
            emit shoppingListFailed(
                tr("The server returned an unreadable shopping list."));
            return;
        }
        if (response->hasError()) {
            emit shoppingListFailed(response->error());
            return;
        }
        if (!response->hasShoppingList()) {
            emit shoppingListFailed(tr("The shopping-list result was empty."));
            return;
        }

        const auto &source = response->shoppingList();
        ShoppingListData shoppingList;
        shoppingList.name = source.name();
        for (const auto &sourceRecipe : source.recipes()) {
            ShoppingListRecipeData recipeData;
            recipeData.recipeId = sourceRecipe.recipeId();
            recipeData.recipeName = sourceRecipe.recipeName();
            recipeData.targetFormName = sourceRecipe.hasTargetForm()
                ? sourceRecipe.targetForm().name() : QString();
            recipeData.scalingFactor = sourceRecipe.scalingFactor();
            recipeData.quantity = static_cast<int>(sourceRecipe.quantity());
            shoppingList.recipes.append(std::move(recipeData));
        }
        for (const auto &sourceIngredient : source.consolidatedIngredients()) {
            ConsolidatedIngredientData ingredient;
            ingredient.name = sourceIngredient.name();
            ingredient.totalQuantity = sourceIngredient.totalQuantity();
            ingredient.unit = sourceIngredient.unit();
            ingredient.category = sourceIngredient.category();
            ingredient.sourceRecipes = sourceIngredient.sourceRecipes();
            ingredient.isChecked = sourceIngredient.isChecked();
            shoppingList.ingredients.append(std::move(ingredient));
        }
        emit shoppingListLoaded(shoppingList);
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::loadTaxonomies(TaxonomyKind kind)
{
    const quint64 generation = ++m_taxonomyGeneration;
    recipe::ListTaxonomiesRequest request;
    request.setTaxonomyType(protoTaxonomyKind(kind));
    request.setIncludeTree(true);
    request.setIncludeCounts(true);

    auto reply = m_client.ListTaxonomies(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, kind, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_taxonomyGeneration)
            return;
        if (!status.isOk()) {
            emit taxonomiesFailed(kind, statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::ListTaxonomiesResponse>();
        if (!response) {
            emit taxonomiesFailed(
                kind, tr("The server returned an unreadable taxonomy tree."));
            return;
        }
        if (response->hasError()) {
            emit taxonomiesFailed(kind, response->error());
            return;
        }
        if (!response->hasTaxonomies()) {
            emit taxonomiesFailed(kind, tr("The taxonomy result was empty."));
            return;
        }

        QList<TaxonomyNodeData> nodes;
        for (const auto &source : response->taxonomies().nodes())
            nodes.append(mapTaxonomyNode(source, kind));
        emit taxonomiesLoaded(kind, nodes);
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::createTaxonomy(const TaxonomyNodeData &node)
{
    const quint64 generation = ++m_taxonomyMutationGeneration;
    recipe::CreateTaxonomyRequest request;
    request.setTaxonomy(protoTaxonomyNode(node));
    auto reply = m_client.CreateTaxonomy(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, kind = node.kind, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_taxonomyMutationGeneration)
            return;
        if (!status.isOk()) {
            emit taxonomyMutationFailed(kind, statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::CreateTaxonomyResponse>();
        if (!response || response->hasError() || !response->hasId_proto()) {
            emit taxonomyMutationFailed(
                kind, response && response->hasError() ? response->error()
                                                       : tr("Taxonomy creation failed."));
            return;
        }
        emit taxonomyMutationSucceeded(kind, tr("Taxonomy created"));
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::updateTaxonomy(const TaxonomyNodeData &node)
{
    const quint64 generation = ++m_taxonomyMutationGeneration;
    recipe::UpdateTaxonomyRequest request;
    request.setTaxonomy(protoTaxonomyNode(node));
    auto reply = m_client.UpdateTaxonomy(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, kind = node.kind, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_taxonomyMutationGeneration)
            return;
        if (!status.isOk()) {
            emit taxonomyMutationFailed(kind, statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::UpdateTaxonomyResponse>();
        if (!response || response->hasError() || !response->hasSuccess()
            || !response->success()) {
            emit taxonomyMutationFailed(
                kind, response && response->hasError() ? response->error()
                                                       : tr("Taxonomy update failed."));
            return;
        }
        emit taxonomyMutationSucceeded(kind, tr("Taxonomy renamed"));
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::deleteTaxonomy(TaxonomyKind kind, qint64 id)
{
    const quint64 generation = ++m_taxonomyMutationGeneration;
    recipe::DeleteTaxonomyRequest request;
    request.setId_proto(id);
    request.setStrategy(recipe::DeleteTaxonomyStrategyGadget::DeleteTaxonomyStrategy::
                        DELETE_TAXONOMY_STRATEGY_REPARENT);
    auto reply = m_client.DeleteTaxonomy(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, kind, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_taxonomyMutationGeneration)
            return;
        if (!status.isOk()) {
            emit taxonomyMutationFailed(kind, statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::DeleteTaxonomyResponse>();
        if (!response || response->hasError() || !response->hasSuccess()
            || !response->success()) {
            emit taxonomyMutationFailed(
                kind, response && response->hasError() ? response->error()
                                                       : tr("Taxonomy deletion failed."));
            return;
        }
        emit taxonomyMutationSucceeded(kind, tr("Taxonomy deleted"));
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::moveTaxonomy(
    TaxonomyKind kind, qint64 id, std::optional<qint64> newParentId)
{
    const quint64 generation = ++m_taxonomyMutationGeneration;
    recipe::MoveTaxonomyRequest request;
    request.setId_proto(id);
    if (newParentId)
        request.setNewParentId(*newParentId);
    auto reply = m_client.MoveTaxonomy(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, kind, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_taxonomyMutationGeneration)
            return;
        if (!status.isOk()) {
            emit taxonomyMutationFailed(kind, statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::MoveTaxonomyResponse>();
        if (!response || response->hasError() || !response->hasSuccess()
            || !response->success()) {
            emit taxonomyMutationFailed(
                kind, response && response->hasError() ? response->error()
                                                       : tr("Taxonomy move failed."));
            return;
        }
        emit taxonomyMutationSucceeded(kind, tr("Taxonomy moved"));
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::scaleRecipe(qint64 recipeId, qint64 targetFormId)
{
    const quint64 generation = ++m_scaleGeneration;
    recipe::ScaleRecipeRequest request;
    request.setRecipeId(recipeId);
    request.setTargetFormId(targetFormId);

    auto reply = m_client.ScaleRecipe(request);
    auto *replyPointer = reply.get();
    connect(replyPointer, &QGrpcCallReply::finished, replyPointer,
            [this, recipeId, targetFormId, generation, reply = std::move(reply)](
                const QGrpcStatus &status) {
        if (generation != m_scaleGeneration)
            return;
        if (!status.isOk()) {
            emit recipeScaleFailed(recipeId, targetFormId, statusMessage(status));
            return;
        }
        const auto response = reply->read<recipe::ScaleRecipeResponse>();
        if (!response) {
            emit recipeScaleFailed(recipeId, targetFormId,
                                   tr("The server returned an unreadable scaling result."));
            return;
        }
        if (response->hasError()) {
            emit recipeScaleFailed(recipeId, targetFormId, response->error());
            return;
        }
        if (!response->hasScaledRecipe()) {
            emit recipeScaleFailed(recipeId, targetFormId,
                                   tr("The scaling result was empty."));
            return;
        }
        emit recipeScaled(recipeId, targetFormId,
                          mapScaledRecipe(response->scaledRecipe()));
    }, Qt::SingleShotConnection);
}

void QtGrpcRecipeGateway::loadThumbnail(qint64 photoId)
{
    loadPhoto(photoId, true);
}

void QtGrpcRecipeGateway::loadFullPhoto(qint64 photoId)
{
    loadPhoto(photoId, false);
}

void QtGrpcRecipeGateway::executeImport(const ImportExecutionPlan &plan)
{
    if (m_importExecutor) {
        emit importFailed(tr("Another import is already running."));
        return;
    }
    m_importExecutor = new ImportGrpcExecutor(&m_client, plan, this);
    connect(m_importExecutor, &ImportGrpcExecutor::progress,
            this, &RecipeGateway::importProgress);
    connect(m_importExecutor, &ImportGrpcExecutor::finished, this,
            [this](const ImportExecutionResult &result) {
        m_importExecutor = nullptr;
        emit importFinished(result);
    });
    connect(m_importExecutor, &ImportGrpcExecutor::failed, this,
            [this](const QString &message) {
        m_importExecutor = nullptr;
        emit importFailed(message);
    });
    m_importExecutor->start();
}

void QtGrpcRecipeGateway::loadPhoto(qint64 photoId, bool thumbnail)
{
    if (photoId <= 0)
        return;
    auto &cache = thumbnail ? m_thumbnailCache : m_fullPhotoCache;
    auto &activeRequests = thumbnail
        ? m_activeThumbnailRequests : m_activeFullPhotoRequests;
    if (const auto *cached = cache.object(photoId)) {
        const QByteArray bytes = *cached;
        QMetaObject::invokeMethod(this, [this, photoId, thumbnail, bytes] {
            if (thumbnail)
                emit thumbnailLoaded(photoId, bytes);
            else
                emit fullPhotoLoaded(photoId, bytes);
        }, Qt::QueuedConnection);
        return;
    }
    if (activeRequests.contains(photoId))
        return;

    activeRequests.insert(photoId);
    recipe::GetPhotoRequest request;
    request.setPhotoId(photoId);
    request.setThumbnail(thumbnail);

    auto stream = m_client.GetPhoto(request);
    auto *streamPointer = stream.get();
    auto bytes = std::make_shared<QByteArray>();
    auto tooLarge = std::make_shared<bool>(false);
    const qsizetype maximumBytes = thumbnail
        ? maximumThumbnailBytes : maximumFullPhotoBytes;

    connect(streamPointer, &QGrpcServerStream::messageReceived, streamPointer,
            [streamPointer, bytes, tooLarge, maximumBytes] {
        const auto chunk = streamPointer->read<recipe::PhotoChunk>();
        if (!chunk || *tooLarge)
            return;
        if (bytes->size() + chunk->chunkData().size() > maximumBytes) {
            *tooLarge = true;
            streamPointer->cancel();
            return;
        }
        bytes->append(chunk->chunkData());
    });

    connect(
        streamPointer, &QGrpcServerStream::finished, streamPointer,
        [this, photoId, thumbnail, bytes, tooLarge, stream = std::move(stream)](
            const QGrpcStatus &status) {
            Q_UNUSED(stream);
            auto &cache = thumbnail ? m_thumbnailCache : m_fullPhotoCache;
            auto &activeRequests = thumbnail
                ? m_activeThumbnailRequests : m_activeFullPhotoRequests;
            activeRequests.remove(photoId);
            if (*tooLarge) {
                const QString message = thumbnail
                    ? tr("Thumbnail exceeded the 8 MB limit.")
                    : tr("Photo exceeded the 32 MB limit.");
                if (thumbnail)
                    emit thumbnailFailed(photoId, message);
                else
                    emit fullPhotoFailed(photoId, message);
                return;
            }
            if (!status.isOk()) {
                if (thumbnail)
                    emit thumbnailFailed(photoId, statusMessage(status));
                else
                    emit fullPhotoFailed(photoId, statusMessage(status));
                return;
            }
            if (bytes->isEmpty()) {
                const QString message = thumbnail
                    ? tr("The server returned an empty thumbnail.")
                    : tr("The server returned an empty photo.");
                if (thumbnail)
                    emit thumbnailFailed(photoId, message);
                else
                    emit fullPhotoFailed(photoId, message);
                return;
            }
            cache.insert(photoId, new QByteArray(*bytes),
                         static_cast<int>(bytes->size()));
            if (thumbnail)
                emit thumbnailLoaded(photoId, *bytes);
            else
                emit fullPhotoLoaded(photoId, *bytes);
        },
        Qt::SingleShotConnection);
}

QString QtGrpcRecipeGateway::statusMessage(const QGrpcStatus &status) const
{
    return status.message().isEmpty()
        ? tr("gRPC request failed with status %1.").arg(static_cast<int>(status.code()))
        : status.message();
}
