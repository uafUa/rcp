// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "recipe_gateway.h"

#include "recipe_client.grpc.qpb.h"

#include <QCache>
#include <QPointer>
#include <QSet>

class ImportGrpcExecutor;

class QtGrpcRecipeGateway final : public RecipeGateway
{
    Q_OBJECT

public:
    explicit QtGrpcRecipeGateway(QObject *parent = nullptr);

    void setEndpoint(const QUrl &endpoint) override;
    void loadRecipes() override;
    void loadRecipe(qint64 recipeId) override;
    void loadMasterIngredients() override;
    void loadBakingForms() override;
    void loadMeasurementUnits() override;
    void generateShoppingList(
        const QList<ShoppingRecipeRequestData> &recipes,
        const QString &listName) override;
    void loadTaxonomies(TaxonomyKind kind) override;
    void createTaxonomy(const TaxonomyNodeData &node) override;
    void updateTaxonomy(const TaxonomyNodeData &node) override;
    void deleteTaxonomy(TaxonomyKind kind, qint64 id) override;
    void moveTaxonomy(TaxonomyKind kind, qint64 id,
                      std::optional<qint64> newParentId) override;
    void scaleRecipe(qint64 recipeId, qint64 targetFormId) override;
    void loadThumbnail(qint64 photoId) override;
    void loadFullPhoto(qint64 photoId) override;
    void executeImport(const ImportExecutionPlan &plan) override;

private:
    void loadPhoto(qint64 photoId, bool thumbnail);
    QString statusMessage(const QGrpcStatus &status) const;

    recipe::RecipeService::Client m_client;
    QSet<qint64> m_activeThumbnailRequests;
    QSet<qint64> m_activeFullPhotoRequests;
    QCache<qint64, QByteArray> m_thumbnailCache;
    QCache<qint64, QByteArray> m_fullPhotoCache;
    quint64 m_listGeneration = 0;
    quint64 m_detailGeneration = 0;
    quint64 m_scaleGeneration = 0;
    quint64 m_ingredientGeneration = 0;
    quint64 m_formGeneration = 0;
    quint64 m_unitGeneration = 0;
    quint64 m_shoppingGeneration = 0;
    quint64 m_taxonomyGeneration = 0;
    quint64 m_taxonomyMutationGeneration = 0;
    QPointer<ImportGrpcExecutor> m_importExecutor;
};
