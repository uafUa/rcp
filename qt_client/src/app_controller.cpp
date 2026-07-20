// SPDX-License-Identifier: GPL-3.0-only

#include "app_controller.h"

#include "qt_grpc_recipe_gateway.h"

#include <QDebug>
#include <QGuiApplication>
#include <QSet>
#include <QSettings>
#include <QTimer>

namespace {
constexpr int maximumRetryAttempts = 4;
}

AppController::AppController(QObject *parent)
    : QObject(parent)
    , m_recipeDetail(this)
    , m_referenceLibrary(this)
    , m_shoppingList(this)
    , m_taxonomy(this)
    , m_import(this)
    , m_gateway(new QtGrpcRecipeGateway(this))
    , m_endpoint(initialEndpoint())
{
    connect(m_gateway, &RecipeGateway::recipesLoaded, this,
            [this](const QList<RecipeSummaryData> &recipes) {
        m_recipeSummaries = recipes;
        m_retryAttempt = 0;
        m_recipeModel.setRecipes(recipes);
        m_shoppingList.setRecipes(recipes);
        setConnectionState(tr("Connected"));
        setStatusMessage(tr("Loaded %1 recipes from %2")
                             .arg(recipes.size())
                             .arg(QUrl(m_endpoint).host()));
        setBusy(false);
        completeImportReferencePart(1);

        QSet<qint64> requestedPhotos;
        for (const auto &recipe : recipes) {
            if (recipe.primaryPhotoId > 0
                && !requestedPhotos.contains(recipe.primaryPhotoId)) {
                requestedPhotos.insert(recipe.primaryPhotoId);
                m_gateway->loadThumbnail(recipe.primaryPhotoId);
            }
        }
    });
    connect(m_gateway, &RecipeGateway::recipesFailed, this,
            [this](const QString &message) {
        if (m_importReferencePending & 1)
            failImportReferenceLoad(message);
        scheduleRetry(m_requestEpoch, message);
    });
    connect(m_gateway, &RecipeGateway::thumbnailLoaded,
            &m_recipeModel, &RecipeListModel::updateThumbnail);
    connect(m_gateway, &RecipeGateway::thumbnailFailed, this,
            [](qint64 photoId, const QString &message) {
        qWarning().noquote() << "Thumbnail" << photoId << "failed:" << message;
    });
    connect(m_gateway, &RecipeGateway::recipeLoaded, this,
            [this](qint64 requestedRecipeId, const RecipeDetailData &recipe) {
        if (requestedRecipeId != m_requestedRecipeId)
            return;
        if (m_pendingPushParent && m_currentDetail) {
            m_detailHistory.append(RecipeDetailSnapshot{
                *m_currentDetail,
                m_currentScaledRecipe,
                m_selectedScaleFormId,
                m_currentPhoto,
            });
        }
        m_pendingPushParent = false;
        m_currentDetail = recipe;
        showRecipeDetail(recipe);
    });
    connect(m_gateway, &RecipeGateway::recipeFailed, this,
            [this](qint64 requestedRecipeId, const QString &message) {
        if (requestedRecipeId != m_requestedRecipeId)
            return;
        m_pendingPushParent = false;
        m_recipeDetail.setLoadError(message);
    });
    connect(m_gateway, &RecipeGateway::masterIngredientsLoaded, this,
            [this](const QList<MasterIngredientData> &ingredients) {
        m_masterIngredients = ingredients;
        m_referenceLibrary.setMasterIngredients(ingredients);
        completeImportReferencePart(4);
    });
    connect(m_gateway, &RecipeGateway::masterIngredientsFailed, this,
            [this](const QString &message) {
        if (m_importReferencePending & 4)
            failImportReferenceLoad(message);
        m_referenceLibrary.setLoadError(QStringLiteral("ingredients"), message);
    });
    connect(m_gateway, &RecipeGateway::bakingFormsLoaded, this,
            [this](const QList<BakingFormData> &forms) {
        m_bakingForms = forms;
        m_recipeDetail.setBakingForms(forms);
        m_referenceLibrary.setBakingForms(forms);
    });
    connect(m_gateway, &RecipeGateway::bakingFormsFailed, this,
            [this](const QString &message) {
        m_referenceLibrary.setLoadError(QStringLiteral("forms"), message);
        qWarning().noquote() << "Baking forms failed:" << message;
    });
    connect(m_gateway, &RecipeGateway::measurementUnitsLoaded, this,
            [this](const QList<MeasurementUnitData> &units) {
        m_measurementUnits = units;
        m_referenceLibrary.setMeasurementUnits(units);
        completeImportReferencePart(2);
    });
    connect(m_gateway, &RecipeGateway::measurementUnitsFailed, this,
            [this](const QString &message) {
        if (m_importReferencePending & 2)
            failImportReferenceLoad(message);
        m_referenceLibrary.setLoadError(QStringLiteral("units"), message);
    });
    connect(m_gateway, &RecipeGateway::shoppingListLoaded,
            &m_shoppingList, &ShoppingListController::setShoppingList);
    connect(m_gateway, &RecipeGateway::shoppingListFailed,
            &m_shoppingList, &ShoppingListController::setLoadError);
    connect(&m_shoppingList, &ShoppingListController::generateRequested,
            m_gateway, &RecipeGateway::generateShoppingList);
    connect(m_gateway, &RecipeGateway::taxonomiesLoaded, this,
            [this](TaxonomyKind kind, const QList<TaxonomyNodeData> &nodes) {
        m_taxonomy.setNodes(kind, nodes);
        if (kind == TaxonomyKind::Category)
            m_categoryTaxonomies = nodes;
        else if (kind == TaxonomyKind::Tag)
            m_tagTaxonomies = nodes;
        else
            m_ingredientTaxonomies = nodes;

        if (!(m_importReferencePending & 8))
            return;
        if (m_importTaxonomyStep == 0 && kind == TaxonomyKind::Category) {
            m_importTaxonomyStep = 1;
            m_gateway->loadTaxonomies(TaxonomyKind::Tag);
        } else if (m_importTaxonomyStep == 1 && kind == TaxonomyKind::Tag) {
            m_importTaxonomyStep = 2;
            m_gateway->loadTaxonomies(TaxonomyKind::Ingredient);
        } else if (m_importTaxonomyStep == 2 && kind == TaxonomyKind::Ingredient) {
            completeImportReferencePart(8);
        }
    });
    connect(m_gateway, &RecipeGateway::taxonomiesFailed, this,
            [this](TaxonomyKind kind, const QString &message) {
        m_taxonomy.setLoadError(kind, message);
        if (m_importReferencePending & 8)
            failImportReferenceLoad(message);
    });
    connect(m_gateway, &RecipeGateway::taxonomyMutationSucceeded,
            &m_taxonomy, &TaxonomyController::completeMutation);
    connect(m_gateway, &RecipeGateway::taxonomyMutationFailed,
            &m_taxonomy, &TaxonomyController::setMutationError);
    connect(&m_taxonomy, &TaxonomyController::loadRequested,
            m_gateway, &RecipeGateway::loadTaxonomies);
    connect(&m_taxonomy, &TaxonomyController::createRequested,
            m_gateway, &RecipeGateway::createTaxonomy);
    connect(&m_taxonomy, &TaxonomyController::updateRequested,
            m_gateway, &RecipeGateway::updateTaxonomy);
    connect(&m_taxonomy, &TaxonomyController::moveRequested,
            m_gateway, &RecipeGateway::moveTaxonomy);
    connect(&m_taxonomy, &TaxonomyController::deleteRequested,
            m_gateway, &RecipeGateway::deleteTaxonomy);
    connect(&m_referenceLibrary, &ReferenceLibraryController::loadRequested,
            this, [this](const QString &section) {
        if (section == QStringLiteral("ingredients"))
            m_gateway->loadMasterIngredients();
        else if (section == QStringLiteral("forms"))
            m_gateway->loadBakingForms();
        else if (section == QStringLiteral("units"))
            m_gateway->loadMeasurementUnits();
    });
    connect(m_gateway, &RecipeGateway::recipeScaled, this,
            [this](qint64 recipeId, qint64 targetFormId,
                   const ScaledRecipeData &scaled) {
        if (!m_currentDetail || m_currentDetail->id != recipeId
            || m_pendingScaleFormId != targetFormId) {
            return;
        }
        m_currentScaledRecipe = scaled;
        m_selectedScaleFormId = targetFormId;
        m_recipeDetail.setScaledRecipe(scaled, targetFormId);
    });
    connect(m_gateway, &RecipeGateway::recipeScaleFailed, this,
            [this](qint64 recipeId, qint64 targetFormId,
                   const QString &message) {
        if (!m_currentDetail || m_currentDetail->id != recipeId
            || m_pendingScaleFormId != targetFormId) {
            return;
        }
        m_recipeDetail.setScalingError(message);
    });
    connect(m_gateway, &RecipeGateway::fullPhotoLoaded, this,
            [this](qint64 photoId, const QByteArray &bytes) {
        if (m_currentDetail && m_currentDetail->primaryPhotoId == photoId) {
            m_currentPhoto = bytes;
            m_recipeDetail.setPhoto(bytes);
        }
    });
    connect(m_gateway, &RecipeGateway::fullPhotoFailed, this,
            [](qint64 photoId, const QString &message) {
        qWarning().noquote() << "Full photo" << photoId << "failed:" << message;
    });

    connect(&m_import, &ImportController::referencesRequested,
            this, &AppController::beginImportReferenceLoad);
    connect(&m_import, &ImportController::executionRequested,
            m_gateway, &RecipeGateway::executeImport);
    connect(m_gateway, &RecipeGateway::importProgress,
            &m_import, &ImportController::setExecutionProgress);
    connect(m_gateway, &RecipeGateway::importFinished,
            this, [this](const ImportExecutionResult &result) {
        m_import.setExecutionResult(result);
        m_referenceLibrary.invalidate();
        m_taxonomy.invalidate();
        reload();
    });
    connect(m_gateway, &RecipeGateway::importFailed,
            &m_import, &ImportController::setExecutionError);

    connect(qGuiApp, &QGuiApplication::applicationStateChanged, this,
            [this](Qt::ApplicationState state) {
        if (state == Qt::ApplicationActive) {
            if (m_wasBackgrounded) {
                m_wasBackgrounded = false;
                reload();
            }
        } else {
            m_wasBackgrounded = true;
            setConnectionState(tr("Backgrounded"));
        }
    });
}

RecipeListModel *AppController::recipeModel()
{
    return &m_recipeModel;
}

RecipeDetailModel *AppController::recipeDetail()
{
    return &m_recipeDetail;
}

ReferenceLibraryController *AppController::referenceLibrary()
{
    return &m_referenceLibrary;
}

ShoppingListController *AppController::shoppingList()
{
    return &m_shoppingList;
}

TaxonomyController *AppController::taxonomy()
{
    return &m_taxonomy;
}

ImportController *AppController::recipeImport()
{
    return &m_import;
}

bool AppController::detailOpen() const
{
    return m_detailOpen;
}

bool AppController::hasDetailParent() const
{
    return !m_detailHistory.isEmpty();
}

QString AppController::endpoint() const
{
    return m_endpoint;
}

QString AppController::connectionState() const
{
    return m_connectionState;
}

QString AppController::statusMessage() const
{
    return m_statusMessage;
}

bool AppController::busy() const
{
    return m_busy;
}

void AppController::start()
{
    m_gateway->setEndpoint(QUrl(m_endpoint));
    m_gateway->loadBakingForms();
    reload();
}

void AppController::reload()
{
    ++m_requestEpoch;
    m_retryAttempt = 0;
    requestRecipes(m_requestEpoch);
}

void AppController::saveEndpoint(const QString &endpoint)
{
    const QString normalized = endpoint.trimmed();
    const QUrl url(normalized);
    if (!url.isValid() || (url.scheme() != QStringLiteral("http")
                           && url.scheme() != QStringLiteral("https"))
        || url.host().isEmpty()) {
        setStatusMessage(tr("Enter a complete http:// or https:// server address."));
        setConnectionState(tr("Configuration error"));
        return;
    }

    m_endpoint = normalized;
    QSettings().setValue(QStringLiteral("server/endpoint"), m_endpoint);
    emit endpointChanged();
    m_gateway->setEndpoint(url);
    m_referenceLibrary.invalidate();
    m_referenceLibrary.reload();
    if (m_referenceLibrary.section() != QStringLiteral("forms"))
        m_gateway->loadBakingForms();
    m_shoppingList.clear();
    m_taxonomy.invalidate();
    m_taxonomy.reload();
    reload();
}

void AppController::setQuery(const QString &query)
{
    m_recipeModel.setQuery(query);
}

void AppController::setCategory(const QString &category)
{
    m_recipeModel.setCategory(category);
}

void AppController::setDifficulty(const QString &difficulty)
{
    m_recipeModel.setDifficulty(difficulty);
}

void AppController::setStressMode(bool enabled)
{
    m_recipeModel.setStressMode(enabled);
}

void AppController::openRecipe(qint64 recipeId)
{
    if (recipeId <= 0)
        return;
    m_detailHistory.clear();
    m_currentDetail.reset();
    m_currentScaledRecipe.reset();
    m_currentPhoto.clear();
    m_selectedScaleFormId = 0;
    requestRecipeDetail(recipeId, false);
}

void AppController::openSubRecipe(qint64 recipeId)
{
    if (recipeId <= 0 || !m_currentDetail)
        return;
    requestRecipeDetail(recipeId, true);
}

void AppController::backFromDetail()
{
    ++m_requestedRecipeId; // Invalidates any detail response already in flight.
    m_pendingPushParent = false;
    if (!m_detailHistory.isEmpty()) {
        restoreRecipeDetail(m_detailHistory.takeLast());
        return;
    }

    m_currentDetail.reset();
    m_currentScaledRecipe.reset();
    m_currentPhoto.clear();
    m_selectedScaleFormId = 0;
    if (m_detailOpen) {
        m_detailOpen = false;
        emit detailOpenChanged();
    }
}

void AppController::scaleCurrentRecipe(qint64 targetFormId)
{
    if (!m_currentDetail)
        return;
    if (targetFormId <= 0) {
        m_pendingScaleFormId = 0;
        m_selectedScaleFormId = 0;
        m_currentScaledRecipe.reset();
        m_recipeDetail.restoreOriginalIngredients();
        return;
    }
    if (m_currentDetail->originalFormId <= 0) {
        m_recipeDetail.setScalingError(
            tr("Scaling requires an original baking form on this recipe."));
        return;
    }

    m_pendingScaleFormId = targetFormId;
    m_recipeDetail.startScaling();
    m_gateway->scaleRecipe(m_currentDetail->id, targetFormId);
}

void AppController::beginImportReferenceLoad()
{
    // Taxonomy loads are serialized because the gateway intentionally keeps
    // only the newest taxonomy request active. The other lists can run in
    // parallel without invalidating each other.
    m_importReferencePending = 1 | 2 | 4 | 8;
    m_importTaxonomyStep = 0;
    m_gateway->loadRecipes();
    m_gateway->loadMeasurementUnits();
    m_gateway->loadMasterIngredients();
    m_gateway->loadTaxonomies(TaxonomyKind::Category);
}

void AppController::completeImportReferencePart(int part)
{
    if (!(m_importReferencePending & part))
        return;
    m_importReferencePending &= ~part;
    if (m_importReferencePending != 0)
        return;

    m_import.setReferences(ImportReferenceData{
        .recipes = m_recipeSummaries,
        .units = m_measurementUnits,
        .categories = m_categoryTaxonomies,
        .tags = m_tagTaxonomies,
        .ingredientTaxonomies = m_ingredientTaxonomies,
        .masterIngredients = m_masterIngredients,
    });
}

void AppController::failImportReferenceLoad(const QString &message)
{
    if (m_importReferencePending == 0)
        return;
    m_importReferencePending = 0;
    m_import.setReferenceError(message);
}

void AppController::requestRecipeDetail(qint64 recipeId, bool pushParent)
{
    m_requestedRecipeId = recipeId;
    m_pendingPushParent = pushParent;
    if (!m_detailOpen) {
        m_detailOpen = true;
        emit detailOpenChanged();
    }
    m_recipeDetail.startLoading();
    m_gateway->loadRecipe(recipeId);
}

void AppController::showRecipeDetail(const RecipeDetailData &recipe)
{
    m_pendingScaleFormId = 0;
    m_selectedScaleFormId = 0;
    m_currentScaledRecipe.reset();
    m_currentPhoto.clear();
    m_recipeDetail.setRecipe(recipe, m_bakingForms);
    if (recipe.primaryPhotoId > 0)
        m_gateway->loadFullPhoto(recipe.primaryPhotoId);
    emit detailOpenChanged();
}

void AppController::restoreRecipeDetail(const RecipeDetailSnapshot &snapshot)
{
    m_pendingScaleFormId = 0;
    m_currentDetail = snapshot.recipe;
    m_currentScaledRecipe = snapshot.scaledRecipe;
    m_selectedScaleFormId = snapshot.selectedFormId;
    m_currentPhoto = snapshot.photo;

    m_recipeDetail.setRecipe(snapshot.recipe, m_bakingForms);
    if (snapshot.scaledRecipe) {
        m_recipeDetail.setScaledRecipe(*snapshot.scaledRecipe,
                                       snapshot.selectedFormId);
    }
    if (!snapshot.photo.isEmpty())
        m_recipeDetail.setPhoto(snapshot.photo);
    else if (snapshot.recipe.primaryPhotoId > 0)
        m_gateway->loadFullPhoto(snapshot.recipe.primaryPhotoId);
    emit detailOpenChanged();
}

void AppController::requestRecipes(quint64 epoch)
{
    if (epoch != m_requestEpoch)
        return;
    setBusy(true);
    setConnectionState(m_retryAttempt == 0 ? tr("Connecting") : tr("Retrying"));
    setStatusMessage(m_retryAttempt == 0
                         ? tr("Connecting to %1...").arg(m_endpoint)
                         : tr("Retry %1 of %2...")
                               .arg(m_retryAttempt)
                               .arg(maximumRetryAttempts - 1));
    m_gateway->loadRecipes();
}

void AppController::scheduleRetry(quint64 epoch, const QString &message)
{
    if (epoch != m_requestEpoch)
        return;
    ++m_retryAttempt;
    if (m_retryAttempt >= maximumRetryAttempts) {
        setBusy(false);
        setConnectionState(tr("Disconnected"));
        setStatusMessage(message);
        return;
    }

    setConnectionState(tr("Retrying"));
    setStatusMessage(tr("%1 Retrying shortly...").arg(message));
    const int delayMilliseconds = 400 * (1 << (m_retryAttempt - 1));
    QTimer::singleShot(delayMilliseconds, this, [this, epoch] {
        requestRecipes(epoch);
    });
}

void AppController::setConnectionState(const QString &state)
{
    if (m_connectionState == state)
        return;
    m_connectionState = state;
    emit connectionStateChanged();
}

void AppController::setStatusMessage(const QString &message)
{
    if (m_statusMessage == message)
        return;
    m_statusMessage = message;
    emit statusMessageChanged();
}

void AppController::setBusy(bool busy)
{
    if (m_busy == busy)
        return;
    m_busy = busy;
    emit busyChanged();
}

QString AppController::initialEndpoint()
{
    const QString environment = qEnvironmentVariable("RECIPE_SERVER_ADDRESS");
    if (!environment.trimmed().isEmpty())
        return environment.trimmed();
    return QSettings().value(QStringLiteral("server/endpoint"),
                             QStringLiteral("http://127.0.0.1:50051"))
        .toString();
}
