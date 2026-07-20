// SPDX-License-Identifier: GPL-3.0-only

#include "import_bundle_loader.h"
#include "import_preview.h"
#include "qt_grpc_recipe_gateway.h"

#include <QtTest>

#include <QSignalSpy>

class LiveImportTest final : public QObject
{
    Q_OBJECT

private slots:
    void importsBundleAgainstDisposableServer();
};

namespace {
template <typename SuccessSignal, typename FailureSignal, typename Start>
QList<QVariant> waitForResult(RecipeGateway &source, SuccessSignal successSignal,
                              FailureSignal failureSignal, Start start,
                              int timeout = 30'000)
{
    QSignalSpy success(&source, successSignal);
    QSignalSpy failure(&source, failureSignal);
    start();
    if (!success.wait(timeout)) {
        const QString message = failure.isEmpty()
            ? QStringLiteral("request timed out") : failure.first().last().toString();
        QTest::qFail(qPrintable(message), __FILE__, __LINE__);
        return {};
    }
    return success.takeFirst();
}
}

void LiveImportTest::importsBundleAgainstDisposableServer()
{
    const QString endpoint = qEnvironmentVariable("RECIPE_IMPORT_TEST_SERVER");
    const QString bundle = qEnvironmentVariable("RECIPE_IMPORT_TEST_BUNDLE");
    if (endpoint.isEmpty() || bundle.isEmpty())
        QSKIP("Set RECIPE_IMPORT_TEST_SERVER and RECIPE_IMPORT_TEST_BUNDLE for this live test.");

    const auto loaded = ImportBundleLoader::load(bundle);
    QVERIFY2(loaded, qPrintable(loaded.error));
    QtGrpcRecipeGateway gateway;
    gateway.setEndpoint(QUrl(endpoint));

    ImportReferenceData references;
    auto result = waitForResult(
        gateway, &RecipeGateway::recipesLoaded, &RecipeGateway::recipesFailed,
        [&gateway] { gateway.loadRecipes(); });
    QVERIFY(!result.isEmpty());
    references.recipes = qvariant_cast<QList<RecipeSummaryData>>(result.first());

    result = waitForResult(
        gateway, &RecipeGateway::measurementUnitsLoaded,
        &RecipeGateway::measurementUnitsFailed,
        [&gateway] { gateway.loadMeasurementUnits(); });
    QVERIFY(!result.isEmpty());
    references.units = qvariant_cast<QList<MeasurementUnitData>>(result.first());

    result = waitForResult(
        gateway, &RecipeGateway::masterIngredientsLoaded,
        &RecipeGateway::masterIngredientsFailed,
        [&gateway] { gateway.loadMasterIngredients(); });
    QVERIFY(!result.isEmpty());
    references.masterIngredients = qvariant_cast<QList<MasterIngredientData>>(result.first());

    const auto loadTaxonomy = [&gateway](TaxonomyKind kind) {
        QSignalSpy success(&gateway, &RecipeGateway::taxonomiesLoaded);
        QSignalSpy failure(&gateway, &RecipeGateway::taxonomiesFailed);
        gateway.loadTaxonomies(kind);
        if (!success.wait(30'000)) {
            const QString message = failure.isEmpty()
                ? QStringLiteral("taxonomy request timed out")
                : failure.first().last().toString();
            QTest::qFail(qPrintable(message), __FILE__, __LINE__);
            return QList<TaxonomyNodeData>{};
        }
        return qvariant_cast<QList<TaxonomyNodeData>>(success.first().at(1));
    };
    references.categories = loadTaxonomy(TaxonomyKind::Category);
    references.tags = loadTaxonomy(TaxonomyKind::Tag);
    references.ingredientTaxonomies = loadTaxonomy(TaxonomyKind::Ingredient);

    const ImportPreviewData preview = buildImportPreview(*loaded.prepared, references);
    QCOMPARE(preview.recipeNames.size(), 3);
    QHash<QString, ImportConflictResolution> resolutions;
    for (const auto &conflict : preview.conflicts) {
        resolutions.insert(conflict.id, ImportConflictResolution{
            .action = ImportConflictAction::Update,
            .renameTo = conflict.suggestedRename,
        });
    }

    QSignalSpy finished(&gateway, &RecipeGateway::importFinished);
    QSignalSpy failed(&gateway, &RecipeGateway::importFailed);
    gateway.executeImport(ImportExecutionPlan{
        .prepared = loaded.prepared,
        .references = references,
        .resolutions = resolutions,
        .mediaPolicy = ImportMediaPolicy::Replace,
    });
    if (!finished.wait(120'000)) {
        const QString message = failed.isEmpty()
            ? QStringLiteral("import timed out") : failed.first().first().toString();
        QFAIL(qPrintable(message));
    }
    const auto execution = qvariant_cast<ImportExecutionResult>(finished.first().first());
    QCOMPARE(execution.created + execution.updated + execution.skipped, 3);
    QCOMPARE(execution.skipped, 0);
    QCOMPARE(execution.uploadedPhotos, 8);
    QCOMPARE(execution.recipeIds.size(), 3);

    int originalMediaCount = 0;
    for (const qint64 recipeId : execution.recipeIds) {
        result = waitForResult(
            gateway, &RecipeGateway::recipeLoaded, &RecipeGateway::recipeFailed,
            [&gateway, recipeId] { gateway.loadRecipe(recipeId); });
        QVERIFY(result.size() >= 2);
        const auto recipe = qvariant_cast<RecipeDetailData>(result.at(1));
        QVERIFY(recipe.importMetadataJson.contains(
            QStringLiteral("unified-json-import-v1")));
        originalMediaCount += recipe.originalMedia.size();
        for (const auto &media : recipe.originalMedia)
            QVERIFY(media.importedPhotoId > 0);
    }
    QCOMPARE(originalMediaCount, 8);
}

QTEST_GUILESS_MAIN(LiveImportTest)

#include "live_import_test.moc"
