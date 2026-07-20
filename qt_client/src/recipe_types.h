// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include <QList>
#include <QMetaType>
#include <QString>
#include <QStringList>

#include <optional>

struct RecipeSummaryData
{
    qint64 id = 0;
    QString name;
    QString category;
    QString difficulty;
    QStringList tags;
    int totalTimeMinutes = 0;
    int servings = 0;
    qint64 primaryPhotoId = 0;
};

struct RecipeIngredientData
{
    QString section;
    bool showSection = false;
    QString name;
    double quantity = 0.0;
    QString unit;
    QString notes;
    bool isSubRecipe = false;
    qint64 subRecipeId = 0;
    QString subRecipeName;
    qint64 id = 0;
    double originalQuantity = 0.0;
    bool hasOriginalQuantity = false;
};

struct RecipeInstructionData
{
    int stepNumber = 0;
    QString description;
    int durationMinutes = 0;
};

struct BakingFormData
{
    qint64 id = 0;
    QString name;
    QString shape;
    double volumeMl = 0.0;
    double surfaceAreaCm2 = 0.0;
    double diameterCm = 0.0;
    double lengthCm = 0.0;
    double widthCm = 0.0;
    double heightCm = 0.0;
    bool hasDiameter = false;
    bool hasLength = false;
    bool hasWidth = false;
    bool hasHeight = false;
    bool isStandard = false;
};

struct MasterIngredientData
{
    qint64 id = 0;
    QString name;
    QString category;
    double densityGMl = 0.0;
    double proteinContent = 0.0;
    double fatContent = 0.0;
    double moistureContent = 0.0;
    QString glutenLevel;
    QStringList commonUnits;
    QStringList substitutions;
    QStringList taxonomyNames;
};

struct MeasurementUnitData
{
    qint64 id = 0;
    QString name;
    QString abbreviation;
    QString physicalEntity;
    double toBaseFactor = 0.0;
    QString description;
    bool isBaseUnit = false;
};

struct ShoppingRecipeRequestData
{
    qint64 recipeId = 0;
    int quantity = 1;
    qint64 targetFormId = 0;
};

struct ShoppingListRecipeData
{
    qint64 recipeId = 0;
    QString recipeName;
    QString targetFormName;
    double scalingFactor = 1.0;
    int quantity = 1;
};

struct ConsolidatedIngredientData
{
    QString name;
    double totalQuantity = 0.0;
    QString unit;
    QString category;
    QStringList sourceRecipes;
    bool isChecked = false;
};

struct ShoppingListData
{
    QString name;
    QList<ShoppingListRecipeData> recipes;
    QList<ConsolidatedIngredientData> ingredients;
};

enum class TaxonomyKind
{
    Category,
    Ingredient,
    Tag,
};

struct TaxonomyNodeData
{
    qint64 id = 0;
    TaxonomyKind kind = TaxonomyKind::Category;
    QString name;
    std::optional<qint64> parentId;
    QString description;
    QString icon;
    QString color;
    int sortOrder = 0;
    QString fullPath;
    int directRecipeCount = 0;
    int totalRecipeCount = 0;
    QList<TaxonomyNodeData> children;
};

struct OriginalMediaData
{
    qint64 id = 0;
    QString mediaType;
    QString sourcePath;
    QString sourceUrl;
    QString sourceTitle;
    QString description;
    qint64 importedPhotoId = 0;
};

struct RecipeDetailData
{
    qint64 id = 0;
    QString name;
    QString description;
    QString category;
    QString difficulty;
    QStringList tags;
    int prepTimeMinutes = 0;
    int bakeTimeMinutes = 0;
    int bakeTemperature = 0;
    int servings = 0;
    QString yieldDescription;
    qint64 originalFormId = 0;
    qint64 primaryPhotoId = 0;
    QList<RecipeIngredientData> ingredients;
    QList<RecipeInstructionData> instructions;
    QString importMetadataJson;
    QList<OriginalMediaData> originalMedia;
};

struct ScaledRecipeData
{
    double scalingFactor = 1.0;
    QList<RecipeIngredientData> ingredients;
    int adjustedBakeTimeMinutes = 0;
    int adjustedTemperature = 0;
    QStringList adjustmentNotes;
    QStringList warnings;
};

Q_DECLARE_METATYPE(RecipeSummaryData)
Q_DECLARE_METATYPE(QList<RecipeSummaryData>)
Q_DECLARE_METATYPE(RecipeDetailData)
Q_DECLARE_METATYPE(ScaledRecipeData)
Q_DECLARE_METATYPE(QList<BakingFormData>)
Q_DECLARE_METATYPE(QList<MasterIngredientData>)
Q_DECLARE_METATYPE(QList<MeasurementUnitData>)
Q_DECLARE_METATYPE(QList<ShoppingRecipeRequestData>)
Q_DECLARE_METATYPE(ShoppingListData)
Q_DECLARE_METATYPE(TaxonomyKind)
Q_DECLARE_METATYPE(TaxonomyNodeData)
Q_DECLARE_METATYPE(QList<TaxonomyNodeData>)
Q_DECLARE_METATYPE(std::optional<qint64>)
