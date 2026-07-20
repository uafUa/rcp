// SPDX-License-Identifier: GPL-3.0-only

#include "recipe_detail_model.h"

#include <QTest>
#include <QVariantMap>

class RecipeDetailModelTest final : public QObject
{
    Q_OBJECT

private slots:
    void mapsRecipeForPresentation();
    void appliesAndRestoresScaling();
    void exposesFailuresWithoutDiscardingRecipe();
};

void RecipeDetailModelTest::mapsRecipeForPresentation()
{
    RecipeDetailData recipe;
    recipe.id = 42;
    recipe.name = QStringLiteral("Test Tart");
    recipe.description = QStringLiteral("A test recipe");
    recipe.tags = {QStringLiteral("fruit"), QStringLiteral("tart")};
    recipe.prepTimeMinutes = 10;
    recipe.bakeTimeMinutes = 20;
    recipe.bakeTemperature = 350;
    recipe.servings = 8;
    recipe.originalFormId = 3;
    recipe.ingredients = {
        {QStringLiteral("Crust"), true, QStringLiteral("Flour"), 125.0,
         QStringLiteral("g"), {}, false, 0, {}},
        {QStringLiteral("Filling"), true, QStringLiteral("Pastry Cream"), 1.0,
         QStringLiteral("batch"), {}, true, 7, QStringLiteral("Pastry Cream")},
    };
    recipe.instructions = {
        {1, QStringLiteral("Mix thoroughly."), 5},
    };
    recipe.importMetadataJson = QStringLiteral(
        R"({"schema":"unified-json-import-v1","import_file":"sample.zip","sources":[{"type":"document","title":"Original recipe"}]})");
    recipe.originalMedia = {
        {11, QStringLiteral("image"), QStringLiteral("images/tart.jpg"), {},
         QStringLiteral("Original tart"), QStringLiteral("Source photograph"), 91},
    };

    RecipeDetailModel model;
    model.setRecipe(recipe, {{9, QStringLiteral("Round pan"),
                              QStringLiteral("round"), 1600.0}});

    QCOMPARE(model.recipeId(), 42);
    QCOMPARE(model.title(), QStringLiteral("Test Tart"));
    QCOMPARE(model.tags(), QStringLiteral("fruit  /  tart"));
    QCOMPARE(model.timeSummary(),
             QStringLiteral("Prep 10 min  /  Bake 20 min  /  Total 30 min"));
    QCOMPARE(model.temperature(), QStringLiteral("350 degrees"));
    QVERIFY(model.canScale());
    QCOMPARE(model.bakingForms().size(), 2);
    QCOMPARE(model.ingredients().size(), 2);

    const auto linkedIngredient = model.ingredients().at(1).toMap();
    QCOMPARE(linkedIngredient.value(QStringLiteral("quantity")).toString(),
             QStringLiteral("1"));
    QCOMPARE(linkedIngredient.value(QStringLiteral("subRecipeId")).toLongLong(), 7);
    QVERIFY(linkedIngredient.value(QStringLiteral("isSubRecipe")).toBool());
    QCOMPARE(model.instructions().at(0).toMap()
                 .value(QStringLiteral("duration")).toString(),
             QStringLiteral("5 min"));
    QVERIFY(model.importProvenance().contains(QStringLiteral("unified-json-import-v1")));
    QVERIFY(model.importProvenance().contains(QStringLiteral("Original recipe")));
    QCOMPARE(model.originalMedia().size(), 1);
    const auto media = model.originalMedia().first().toMap();
    QCOMPARE(media.value(QStringLiteral("title")).toString(),
             QStringLiteral("Original tart"));
    QVERIFY(media.value(QStringLiteral("linked")).toBool());
    QVERIFY(media.value(QStringLiteral("status")).toString()
                .contains(QStringLiteral("91")));
}

void RecipeDetailModelTest::appliesAndRestoresScaling()
{
    RecipeDetailData recipe;
    recipe.id = 42;
    recipe.name = QStringLiteral("Test Tart");
    recipe.ingredients = {
        {{}, false, QStringLiteral("Flour"), 100.0, QStringLiteral("g"),
         {}, false, 0, {}},
    };

    RecipeDetailModel model;
    model.setRecipe(recipe, {});

    ScaledRecipeData scaled;
    scaled.scalingFactor = 1.5;
    scaled.ingredients = {
        {{}, false, QStringLiteral("Flour"), 150.0, QStringLiteral("g"),
         {}, false, 0, {}, 0, 100.0, true},
    };
    scaled.adjustedBakeTimeMinutes = 32;
    scaled.adjustedTemperature = 350;
    scaled.adjustmentNotes = {QStringLiteral("Check early")};
    scaled.warnings = {QStringLiteral("Large form")};

    model.startScaling();
    QVERIFY(model.scaling());
    model.setScaledRecipe(scaled, 22);

    QVERIFY(!model.scaling());
    QCOMPARE(model.scalingFactor(), QStringLiteral("1.50x quantities"));
    QCOMPARE(model.selectedBakingFormId(), 22);
    QVERIFY(model.scalingAdjustment().contains(QStringLiteral("Bake 32 min")));
    QCOMPARE(model.scalingWarnings(), QStringLiteral("Large form"));
    QCOMPARE(model.ingredients().at(0).toMap()
                 .value(QStringLiteral("quantity")).toString(),
             QStringLiteral("150"));
    QCOMPARE(model.ingredients().at(0).toMap()
                 .value(QStringLiteral("originalQuantity")).toString(),
             QStringLiteral("100"));
    QVERIFY(model.ingredients().at(0).toMap()
                .value(QStringLiteral("showOriginal")).toBool());

    model.restoreOriginalIngredients();
    QCOMPARE(model.selectedBakingFormId(), 0);
    QCOMPARE(model.ingredients().at(0).toMap()
                 .value(QStringLiteral("quantity")).toString(),
             QStringLiteral("100"));
    QVERIFY(model.scalingFactor().isEmpty());
}

void RecipeDetailModelTest::exposesFailuresWithoutDiscardingRecipe()
{
    RecipeDetailData recipe;
    recipe.id = 42;
    recipe.name = QStringLiteral("Test Tart");

    RecipeDetailModel model;
    model.setRecipe(recipe, {});
    model.setScalingError(QStringLiteral("Scaling unavailable"));
    QCOMPARE(model.title(), QStringLiteral("Test Tart"));
    QCOMPARE(model.scalingWarnings(), QStringLiteral("Scaling unavailable"));

    model.startLoading();
    QVERIFY(model.loading());
    model.setLoadError(QStringLiteral("Server unavailable"));
    QVERIFY(model.hasError());
    QCOMPARE(model.errorMessage(), QStringLiteral("Server unavailable"));
    QCOMPARE(model.title(), QStringLiteral("Test Tart"));
}

QTEST_APPLESS_MAIN(RecipeDetailModelTest)

#include "recipe_detail_model_test.moc"
