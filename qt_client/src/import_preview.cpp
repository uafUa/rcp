// SPDX-License-Identifier: GPL-3.0-only

#include "import_preview.h"

#include <QFileInfo>
#include <QMap>
#include <QSet>

#include <limits>

namespace {
void collectTaxonomyNames(const QList<TaxonomyNodeData> &nodes,
                          QSet<QString> &names)
{
    for (const auto &node : nodes) {
        names.insert(importNameKey(node.name));
        collectTaxonomyNames(node.children, names);
    }
}

QStringList missingNames(const QStringList &values, const QSet<QString> &known)
{
    QMap<QString, QString> sorted;
    for (const QString &value : values) {
        const QString trimmed = value.trimmed();
        const QString key = importNameKey(trimmed);
        if (!trimmed.isEmpty() && !known.contains(key))
            sorted.insert(key, trimmed);
    }
    return sorted.values();
}

QString suggestedRename(const QString &name, const QSet<QString> &reserved)
{
    const QString base = QObject::tr("%1 (imported)").arg(name);
    if (!reserved.contains(importNameKey(base)))
        return base;
    for (int index = 2; index < std::numeric_limits<int>::max(); ++index) {
        const QString candidate = QObject::tr("%1 (imported %2)").arg(name).arg(index);
        if (!reserved.contains(importNameKey(candidate)))
            return candidate;
    }
    return base;
}
}

ImportPreviewData buildImportPreview(const PreparedImportData &prepared,
                                     const ImportReferenceData &references)
{
    ImportPreviewData preview;
    preview.canImport = !prepared.recipes.isEmpty();

    QHash<QString, QPair<qint64, QString>> existingRecipes;
    QSet<QString> knownUnits;
    QSet<QString> knownCategories;
    QSet<QString> knownTags;
    QSet<QString> knownIngredientTaxonomies;
    QSet<QString> knownMasters;
    QSet<QString> importedReferences;
    for (const auto &recipe : references.recipes)
        existingRecipes.insert(importNameKey(recipe.name), {recipe.id, recipe.name});
    for (const auto &unit : references.units) {
        knownUnits.insert(importUnitKey(unit.name));
        knownUnits.insert(importUnitKey(unit.abbreviation));
    }
    collectTaxonomyNames(references.categories, knownCategories);
    collectTaxonomyNames(references.tags, knownTags);
    collectTaxonomyNames(references.ingredientTaxonomies,
                         knownIngredientTaxonomies);
    for (const auto &master : references.masterIngredients)
        knownMasters.insert(importNameKey(master.name));
    for (const auto &recipe : prepared.recipes) {
        for (const auto &key : recipe.referenceKeys())
            importedReferences.insert(key);
    }

    QStringList categoryNames;
    QStringList tagNames;
    QStringList ingredientTaxonomyNames;
    QStringList masterNames;
    QSet<QString> normalizedUnits;
    QSet<QString> unresolvedUnits;
    QHash<QString, QString> seenImportNames;
    QSet<QString> reservedNames;
    for (auto iterator = existingRecipes.cbegin(); iterator != existingRecipes.cend(); ++iterator)
        reservedNames.insert(iterator.key());
    for (const auto &recipe : prepared.recipes)
        reservedNames.insert(importNameKey(recipe.name));

    for (const auto &recipe : prepared.recipes) {
        preview.recipeNames.append(recipe.name);
        preview.ingredientSetCount += recipe.ingredientSets.size();
        preview.instructionCount += recipe.instructions.size();
        preview.mediaCount += recipe.media.size();
        categoryNames.append(recipe.effectiveCategories());
        tagNames.append(recipe.effectiveTags());
        const auto ingredients = recipe.ingredients();
        preview.ingredientCount += ingredients.size();
        if (ingredients.isEmpty()) {
            preview.warnings.append(
                QObject::tr("Recipe '%1' has no ingredients.").arg(recipe.name));
        }
        if (recipe.instructions.isEmpty()) {
            preview.warnings.append(
                QObject::tr("Recipe '%1' has no instructions.").arg(recipe.name));
        }

        for (const auto *ingredient : ingredients) {
            const QString masterName = ingredient->hasMasterIngredient
                && !ingredient->masterIngredient.name.trimmed().isEmpty()
                ? ingredient->masterIngredient.name : ingredient->name;
            masterNames.append(masterName);
            if (ingredient->hasMasterIngredient)
                ingredientTaxonomyNames.append(
                    ingredient->masterIngredient.taxonomyNames);

            const QString original = !ingredient->unitAbbreviation.trimmed().isEmpty()
                ? ingredient->unitAbbreviation.trimmed() : ingredient->unit.trimmed();
            const ImportUnitRule normalized = prepared.unitMapping.normalize(original);
            if (importUnitKey(original) != importUnitKey(normalized.abbreviation)) {
                normalizedUnits.insert(
                    QObject::tr("%1 -> %2").arg(original, normalized.abbreviation));
            }
            if (original.isEmpty()
                || !knownUnits.contains(importUnitKey(normalized.abbreviation))) {
                unresolvedUnits.insert(original.isEmpty()
                    ? QObject::tr("(empty unit)") : original);
            }
            if (ingredient->isSubRecipe
                && !ingredient->subRecipeReference.trimmed().isEmpty()) {
                const QString key = importNameKey(ingredient->subRecipeReference);
                if (!importedReferences.contains(key)
                    && !existingRecipes.contains(key)) {
                    preview.warnings.append(QObject::tr(
                        "Sub-recipe reference '%1' is unresolved for ingredient '%2'.")
                        .arg(ingredient->subRecipeReference, ingredient->name));
                }
            }
        }

        for (const auto &media : recipe.media) {
            if (media.type.compare(QStringLiteral("image"), Qt::CaseInsensitive) != 0) {
                preview.warnings.append(QObject::tr(
                    "Recipe '%1' contains unsupported media type '%2'.")
                    .arg(recipe.name, media.type));
                continue;
            }
            const QString path = resolveImportMediaPath(recipe, media.file);
            if (path.isEmpty() || !QFileInfo(path).isFile()) {
                preview.warnings.append(QObject::tr(
                    "Media file not found: %1 (recipe '%2').")
                    .arg(media.file, recipe.name));
            }
        }

        const QString key = importNameKey(recipe.name);
        const auto existing = existingRecipes.constFind(key);
        const auto duplicate = seenImportNames.constFind(key);
        if (existing != existingRecipes.cend() || duplicate != seenImportNames.cend()) {
            ImportConflictData conflict;
            conflict.id = QStringLiteral("recipe:%1:%2")
                              .arg(recipe.sourceIndex).arg(key);
            conflict.recipeIndex = recipe.sourceIndex;
            conflict.incomingName = recipe.name;
            if (existing != existingRecipes.cend()) {
                conflict.existingId = existing->first;
                conflict.existingName = existing->second;
            } else {
                conflict.existingName = duplicate.value();
            }
            conflict.suggestedRename = suggestedRename(recipe.name, reservedNames);
            preview.conflicts.append(std::move(conflict));
        }
        seenImportNames.insert(key, recipe.name);
    }

    preview.categoriesToCreate = missingNames(categoryNames, knownCategories);
    preview.tagsToCreate = missingNames(tagNames, knownTags);
    preview.ingredientTaxonomiesToCreate = missingNames(
        ingredientTaxonomyNames, knownIngredientTaxonomies);
    preview.masterIngredientsToCreate = missingNames(masterNames, knownMasters);
    preview.normalizedUnits = normalizedUnits.values();
    preview.normalizedUnits.sort(Qt::CaseInsensitive);
    preview.unresolvedUnits = unresolvedUnits.values();
    preview.unresolvedUnits.sort(Qt::CaseInsensitive);
    if (!preview.unresolvedUnits.isEmpty()) {
        preview.warnings.append(QObject::tr(
            "Unknown units will remain text-only: %1.")
            .arg(preview.unresolvedUnits.join(QStringLiteral(", "))));
    }
    return preview;
}
