// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "recipe_types.h"

#include <QHash>
#include <QJsonValue>
#include <QList>
#include <QSharedPointer>
#include <QString>
#include <QStringList>
#include <QTemporaryDir>

struct ImportSourceData
{
    QString type;
    QString file;
    QString url;
    QString title;
};

struct ImportMediaData
{
    QString type;
    QString file;
    QString description;
};

struct ImportMasterIngredientData
{
    QString name;
    QStringList taxonomyNames;
    QString legacyCategory;
};

struct ImportIngredientData
{
    QString name;
    double quantity = 0.0;
    QString unit;
    QString unitAbbreviation;
    QString notes;
    bool isSubRecipe = false;
    QString subRecipeReference;
    QString subRecipeName;
    int subRecipeServings = 0;
    bool hasSubRecipeServings = false;
    ImportMasterIngredientData masterIngredient;
    bool hasMasterIngredient = false;
};

struct ImportIngredientSetData
{
    QString name;
    QList<ImportIngredientData> ingredients;
};

struct ImportInstructionData
{
    int stepNumber = 0;
    bool hasStepNumber = false;
    QString description;
    int durationMinutes = 0;
    bool hasDuration = false;
};

struct ImportRecipeData
{
    QString name;
    QList<QJsonValue> externalReferences;
    QString description;
    bool hasDescription = false;
    int prepTimeMinutes = 0;
    bool hasPrepTime = false;
    int bakeTimeMinutes = 0;
    bool hasBakeTime = false;
    int bakeTemperature = 0;
    bool hasBakeTemperature = false;
    int servings = 0;
    bool hasServings = false;
    QString difficulty;
    bool hasDifficulty = false;
    QString yieldDescription;
    bool hasYieldDescription = false;
    QString legacyCategory;
    QStringList legacyTags;
    QStringList categories;
    QStringList tags;
    QList<ImportSourceData> sources;
    QList<ImportMediaData> media;
    QList<ImportIngredientSetData> ingredientSets;
    QList<ImportInstructionData> instructions;
    QString sourcePath;
    QString sourceLabel;
    int sourceIndex = 0;

    QStringList effectiveCategories() const;
    QStringList effectiveTags() const;
    QList<const ImportIngredientData *> ingredients() const;
    QStringList referenceKeys() const;
};

struct ImportUnitRule
{
    QString abbreviation;
    double multiplier = 1.0;
};

struct ImportUnitMapping
{
    QHash<QString, ImportUnitRule> aliases;
    QString sourcePath;

    ImportUnitRule normalize(const QString &value) const;
};

struct PreparedImportData
{
    QList<ImportRecipeData> recipes;
    ImportUnitMapping unitMapping;
    // ZIP extraction and Android content copies must live through execution.
    QSharedPointer<QTemporaryDir> workspace;
    QString displayPath;
};

struct ImportConflictData
{
    QString id;
    int recipeIndex = 0;
    QString incomingName;
    qint64 existingId = 0;
    QString existingName;
    QString suggestedRename;
};

struct ImportPreviewData
{
    QStringList recipeNames;
    int ingredientSetCount = 0;
    int ingredientCount = 0;
    int instructionCount = 0;
    int mediaCount = 0;
    QStringList categoriesToCreate;
    QStringList tagsToCreate;
    QStringList ingredientTaxonomiesToCreate;
    QStringList masterIngredientsToCreate;
    QStringList normalizedUnits;
    QStringList unresolvedUnits;
    QStringList warnings;
    QList<ImportConflictData> conflicts;
    bool canImport = false;
};

struct ImportReferenceData
{
    QList<RecipeSummaryData> recipes;
    QList<MeasurementUnitData> units;
    QList<TaxonomyNodeData> categories;
    QList<TaxonomyNodeData> tags;
    QList<TaxonomyNodeData> ingredientTaxonomies;
    QList<MasterIngredientData> masterIngredients;
};

enum class ImportConflictAction
{
    Update,
    Skip,
    Rename,
};

struct ImportConflictResolution
{
    ImportConflictAction action = ImportConflictAction::Update;
    QString renameTo;
};

enum class ImportMediaPolicy
{
    Skip,
    Append,
    Replace,
};

struct ImportExecutionPlan
{
    QSharedPointer<PreparedImportData> prepared;
    ImportReferenceData references;
    QHash<QString, ImportConflictResolution> resolutions;
    ImportMediaPolicy mediaPolicy = ImportMediaPolicy::Append;
};

struct ImportExecutionResult
{
    int created = 0;
    int updated = 0;
    int skipped = 0;
    int uploadedPhotos = 0;
    QList<qint64> recipeIds;
    QStringList warnings;
};

QString importNameKey(const QString &value);
QString importUnitKey(const QString &value);
QString resolveImportMediaPath(const ImportRecipeData &recipe,
                               const QString &reference);

Q_DECLARE_METATYPE(ImportReferenceData)
Q_DECLARE_METATYPE(ImportExecutionPlan)
Q_DECLARE_METATYPE(ImportExecutionResult)
