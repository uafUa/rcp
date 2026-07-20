// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "recipe_detail_model.h"
#include "recipe_list_model.h"
#include "import_controller.h"
#include "reference_library_controller.h"
#include "shopping_list_controller.h"
#include "taxonomy_controller.h"

#include <QByteArray>
#include <QObject>
#include <QUrl>
#include <QtQmlIntegration/qqmlintegration.h>

#include <optional>

class QtGrpcRecipeGateway;

class AppController : public QObject
{
    Q_OBJECT
    QML_NAMED_ELEMENT(App)
    QML_SINGLETON
    Q_PROPERTY(RecipeListModel *recipeModel READ recipeModel CONSTANT)
    Q_PROPERTY(RecipeDetailModel *recipeDetail READ recipeDetail CONSTANT)
    Q_PROPERTY(ReferenceLibraryController *referenceLibrary READ referenceLibrary CONSTANT)
    Q_PROPERTY(ShoppingListController *shoppingList READ shoppingList CONSTANT)
    Q_PROPERTY(TaxonomyController *taxonomy READ taxonomy CONSTANT)
    Q_PROPERTY(ImportController *recipeImport READ recipeImport CONSTANT)
    Q_PROPERTY(bool detailOpen READ detailOpen NOTIFY detailOpenChanged)
    Q_PROPERTY(bool hasDetailParent READ hasDetailParent NOTIFY detailOpenChanged)
    Q_PROPERTY(QString endpoint READ endpoint NOTIFY endpointChanged)
    Q_PROPERTY(QString connectionState READ connectionState NOTIFY connectionStateChanged)
    Q_PROPERTY(QString statusMessage READ statusMessage NOTIFY statusMessageChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)

public:
    explicit AppController(QObject *parent = nullptr);

    RecipeListModel *recipeModel();
    RecipeDetailModel *recipeDetail();
    ReferenceLibraryController *referenceLibrary();
    ShoppingListController *shoppingList();
    TaxonomyController *taxonomy();
    ImportController *recipeImport();
    bool detailOpen() const;
    bool hasDetailParent() const;
    QString endpoint() const;
    QString connectionState() const;
    QString statusMessage() const;
    bool busy() const;

    Q_INVOKABLE void start();

    Q_INVOKABLE void reload();
    Q_INVOKABLE void saveEndpoint(const QString &endpoint);
    Q_INVOKABLE void setQuery(const QString &query);
    Q_INVOKABLE void setCategory(const QString &category);
    Q_INVOKABLE void setDifficulty(const QString &difficulty);
    Q_INVOKABLE void setStressMode(bool enabled);
    Q_INVOKABLE void openRecipe(qint64 recipeId);
    Q_INVOKABLE void openSubRecipe(qint64 recipeId);
    Q_INVOKABLE void backFromDetail();
    Q_INVOKABLE void scaleCurrentRecipe(qint64 targetFormId);

signals:
    void endpointChanged();
    void connectionStateChanged();
    void statusMessageChanged();
    void busyChanged();
    void detailOpenChanged();

private:
    struct RecipeDetailSnapshot
    {
        RecipeDetailData recipe;
        std::optional<ScaledRecipeData> scaledRecipe;
        qint64 selectedFormId = 0;
        QByteArray photo;
    };

    void requestRecipeDetail(qint64 recipeId, bool pushParent);
    void showRecipeDetail(const RecipeDetailData &recipe);
    void restoreRecipeDetail(const RecipeDetailSnapshot &snapshot);
    void requestRecipes(quint64 epoch);
    void scheduleRetry(quint64 epoch, const QString &message);
    void setConnectionState(const QString &state);
    void setStatusMessage(const QString &message);
    void setBusy(bool busy);
    void beginImportReferenceLoad();
    void completeImportReferencePart(int part);
    void failImportReferenceLoad(const QString &message);
    static QString initialEndpoint();

    RecipeListModel m_recipeModel;
    RecipeDetailModel m_recipeDetail;
    ReferenceLibraryController m_referenceLibrary;
    ShoppingListController m_shoppingList;
    TaxonomyController m_taxonomy;
    ImportController m_import;
    QtGrpcRecipeGateway *m_gateway = nullptr;
    QString m_endpoint;
    QString m_connectionState = QStringLiteral("Idle");
    QString m_statusMessage;
    quint64 m_requestEpoch = 0;
    int m_retryAttempt = 0;
    bool m_busy = false;
    bool m_wasBackgrounded = false;
    bool m_detailOpen = false;
    bool m_pendingPushParent = false;
    qint64 m_requestedRecipeId = 0;
    qint64 m_pendingScaleFormId = 0;
    qint64 m_selectedScaleFormId = 0;
    QList<BakingFormData> m_bakingForms;
    QList<RecipeDetailSnapshot> m_detailHistory;
    std::optional<RecipeDetailData> m_currentDetail;
    std::optional<ScaledRecipeData> m_currentScaledRecipe;
    QByteArray m_currentPhoto;
    QList<RecipeSummaryData> m_recipeSummaries;
    QList<MasterIngredientData> m_masterIngredients;
    QList<MeasurementUnitData> m_measurementUnits;
    QList<TaxonomyNodeData> m_categoryTaxonomies;
    QList<TaxonomyNodeData> m_tagTaxonomies;
    QList<TaxonomyNodeData> m_ingredientTaxonomies;
    int m_importReferencePending = 0;
    int m_importTaxonomyStep = 0;
};
