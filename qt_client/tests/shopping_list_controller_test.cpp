// SPDX-License-Identifier: GPL-3.0-only

#include "shopping_list_controller.h"

#include <QSignalSpy>
#include <QtTest>

class ShoppingListControllerTest : public QObject
{
    Q_OBJECT

private slots:
    void selectionAndGenerationRequest();
    void consolidatedRowsAndCheckedState();
};

void ShoppingListControllerTest::selectionAndGenerationRequest()
{
    qRegisterMetaType<QList<ShoppingRecipeRequestData>>();
    ShoppingListController controller;
    controller.setRecipes({
        RecipeSummaryData{1, QStringLiteral("Tart"), QStringLiteral("Pastry"),
                          {}, {}, 0, 8, 0},
        RecipeSummaryData{2, QStringLiteral("Bread"), QStringLiteral("Bread"),
                          {}, {}, 0, 12, 0},
    });

    controller.toggleRecipe(1);
    controller.setRecipeQuantity(1, 3);
    controller.toggleRecipe(2);
    QCOMPARE(controller.selectedRecipeCount(), 2);

    QSignalSpy spy(&controller, &ShoppingListController::generateRequested);
    controller.generate();
    QCOMPARE(spy.count(), 1);
    const auto requests = qvariant_cast<QList<ShoppingRecipeRequestData>>(
        spy.takeFirst().at(0));
    QCOMPARE(requests.size(), 2);
    QCOMPARE(requests.at(0).recipeId, 1);
    QCOMPARE(requests.at(0).quantity, 3);
    QVERIFY(controller.loading());

    controller.setLoadError(QStringLiteral("offline"));
    QVERIFY(controller.hasError());
    QVERIFY(!controller.loading());
}

void ShoppingListControllerTest::consolidatedRowsAndCheckedState()
{
    ShoppingListController controller;
    controller.setRecipes({RecipeSummaryData{
        1, QStringLiteral("Tart"), {}, {}, {}, 0, 8, 0}});
    controller.toggleRecipe(1);

    ShoppingListData result;
    result.name = QStringLiteral("Weekend bake");
    result.ingredients = {
        ConsolidatedIngredientData{QStringLiteral("Butter"), 250.0,
                                   QStringLiteral("g"), QStringLiteral("Dairy"),
                                   {QStringLiteral("Tart")}, false},
        ConsolidatedIngredientData{QStringLiteral("Flour"), 500.5,
                                   QStringLiteral("g"), QStringLiteral("Flours"),
                                   {QStringLiteral("Tart")}, false},
        ConsolidatedIngredientData{QStringLiteral("Salt"), 5.0,
                                   QStringLiteral("g"), QString(),
                                   {QStringLiteral("Tart")}, false},
    };
    controller.setShoppingList(result);

    QVERIFY(controller.hasResults());
    QCOMPARE(controller.ingredientCount(), 3);
    QCOMPARE(controller.categoryCount(), 3);
    const auto rows = controller.ingredientItems();
    QCOMPARE(rows.at(0).toMap().value(QStringLiteral("category")).toString(),
             QStringLiteral("Dairy"));
    QCOMPARE(rows.at(1).toMap().value(QStringLiteral("quantity")).toString(),
             QStringLiteral("500.5"));

    const int sourceIndex = rows.at(1).toMap()
                                .value(QStringLiteral("itemIndex")).toInt();
    controller.toggleIngredientChecked(sourceIndex);
    QCOMPARE(controller.checkedCount(), 1);
    controller.checkAll();
    QCOMPARE(controller.checkedCount(), 3);
    controller.uncheckAll();
    QCOMPARE(controller.checkedCount(), 0);

    controller.setRecipeQuantity(1, 2);
    QVERIFY(!controller.hasResults());
    QCOMPARE(controller.ingredientCount(), 0);
}

QTEST_APPLESS_MAIN(ShoppingListControllerTest)

#include "shopping_list_controller_test.moc"
