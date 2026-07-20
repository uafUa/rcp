// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "import_types.h"

#include <QObject>
#include <QUrl>

class RecipeGateway : public QObject
{
    Q_OBJECT

public:
    using QObject::QObject;
    ~RecipeGateway() override = default;

    virtual void setEndpoint(const QUrl &endpoint) = 0;
    virtual void loadRecipes() = 0;
    virtual void loadRecipe(qint64 recipeId) = 0;
    virtual void loadMasterIngredients() = 0;
    virtual void loadBakingForms() = 0;
    virtual void loadMeasurementUnits() = 0;
    virtual void generateShoppingList(
        const QList<ShoppingRecipeRequestData> &recipes,
        const QString &listName) = 0;
    virtual void loadTaxonomies(TaxonomyKind kind) = 0;
    virtual void createTaxonomy(const TaxonomyNodeData &node) = 0;
    virtual void updateTaxonomy(const TaxonomyNodeData &node) = 0;
    virtual void deleteTaxonomy(TaxonomyKind kind, qint64 id) = 0;
    virtual void moveTaxonomy(TaxonomyKind kind, qint64 id,
                              std::optional<qint64> newParentId) = 0;
    virtual void scaleRecipe(qint64 recipeId, qint64 targetFormId) = 0;
    virtual void loadThumbnail(qint64 photoId) = 0;
    virtual void loadFullPhoto(qint64 photoId) = 0;
    virtual void executeImport(const ImportExecutionPlan &plan) = 0;

signals:
    void recipesLoaded(const QList<RecipeSummaryData> &recipes);
    void recipesFailed(const QString &message);
    void recipeLoaded(qint64 requestedRecipeId, const RecipeDetailData &recipe);
    void recipeFailed(qint64 requestedRecipeId, const QString &message);
    void masterIngredientsLoaded(const QList<MasterIngredientData> &ingredients);
    void masterIngredientsFailed(const QString &message);
    void bakingFormsLoaded(const QList<BakingFormData> &forms);
    void bakingFormsFailed(const QString &message);
    void measurementUnitsLoaded(const QList<MeasurementUnitData> &units);
    void measurementUnitsFailed(const QString &message);
    void shoppingListLoaded(const ShoppingListData &shoppingList);
    void shoppingListFailed(const QString &message);
    void taxonomiesLoaded(TaxonomyKind kind,
                          const QList<TaxonomyNodeData> &nodes);
    void taxonomiesFailed(TaxonomyKind kind, const QString &message);
    void taxonomyMutationSucceeded(TaxonomyKind kind, const QString &action);
    void taxonomyMutationFailed(TaxonomyKind kind, const QString &message);
    void recipeScaled(qint64 recipeId, qint64 targetFormId,
                      const ScaledRecipeData &recipe);
    void recipeScaleFailed(qint64 recipeId, qint64 targetFormId,
                           const QString &message);
    void thumbnailLoaded(qint64 photoId, const QByteArray &bytes);
    void thumbnailFailed(qint64 photoId, const QString &message);
    void fullPhotoLoaded(qint64 photoId, const QByteArray &bytes);
    void fullPhotoFailed(qint64 photoId, const QString &message);
    void importProgress(const QString &message);
    void importFinished(const ImportExecutionResult &result);
    void importFailed(const QString &message);
};
