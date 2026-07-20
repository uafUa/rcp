// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "import_types.h"

#include "recipe.qpb.h"
#include "recipe_client.grpc.qpb.h"

#include <QObject>

class ImportGrpcExecutor final : public QObject
{
    Q_OBJECT

public:
    ImportGrpcExecutor(recipe::RecipeService::Client *client,
                       ImportExecutionPlan plan, QObject *parent = nullptr);

    void start();

signals:
    void progress(const QString &message);
    void finished(const ImportExecutionResult &result);
    void failed(const QString &message);

private:
    struct TaxonomyRequirement
    {
        TaxonomyKind kind = TaxonomyKind::Category;
        QString name;
    };

    struct MasterRequirement
    {
        QString name;
        QStringList taxonomyNames;
        QString legacyCategory;
    };

    struct ExecutionEntry
    {
        int sourceIndex = 0;
        qint64 recipeId = 0;
        QString finalName;
        bool updated = false;
        recipe::Recipe proto;
        QList<QPair<int, qint64>> uploadedMedia;
        qint64 firstUploadedPhoto = 0;
    };

    void initializeReferences();
    void prepareNextRecipe();
    void ensureNextTaxonomy();
    void ensureNextMaster();
    void persistCurrentRecipe();
    void persistSecondPass();
    void beginNextMediaEntry();
    void loadPhotosForReplacement();
    void deleteNextPhoto();
    void uploadNextMedia();
    void setPrimaryPhoto();
    void linkUploadedMedia();
    void finishMediaEntry();
    void finishSuccessfully();
    void fail(const QString &message);
    void warn(const QString &message);

    recipe::Recipe buildRecipe(const ImportRecipeData &source,
                               const QString &finalName,
                               bool resolveSubRecipes) const;
    recipe::RecipeImportData buildImportData(const ImportRecipeData &source) const;
    recipe::TaxonomyNode taxonomyProto(const TaxonomyNodeData &source) const;
    QHash<QString, TaxonomyNodeData> &taxonomyCache(TaxonomyKind kind);
    const QHash<QString, TaxonomyNodeData> &taxonomyCache(TaxonomyKind kind) const;
    QString uniqueName(const QString &requested) const;
    QString statusMessage(const QGrpcStatus &status) const;

    recipe::RecipeService::Client *m_client = nullptr;
    ImportExecutionPlan m_plan;
    ImportExecutionResult m_result;
    QHash<QString, QPair<qint64, QString>> m_recipes;
    QHash<QString, MeasurementUnitData> m_units;
    QHash<QString, TaxonomyNodeData> m_categories;
    QHash<QString, TaxonomyNodeData> m_tags;
    QHash<QString, TaxonomyNodeData> m_ingredientTaxonomies;
    QHash<QString, qint64> m_masters;
    QHash<QString, qint64> m_importedIds;
    QList<ExecutionEntry> m_entries;
    QList<TaxonomyRequirement> m_taxonomyRequirements;
    QList<MasterRequirement> m_masterRequirements;
    QList<qint64> m_photosToDelete;
    int m_recipeIndex = 0;
    int m_taxonomyIndex = 0;
    int m_masterIndex = 0;
    int m_secondPassIndex = 0;
    int m_mediaEntryIndex = 0;
    int m_mediaIndex = 0;
    QString m_currentFinalName;
    qint64 m_currentTargetId = 0;
    bool m_currentUpdated = false;
    bool m_stopped = false;
};
