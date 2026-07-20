// SPDX-License-Identifier: GPL-3.0-only

#include "reference_library_controller.h"

#include <QTest>

class ReferenceLibraryControllerTest final : public QObject
{
    Q_OBJECT

private slots:
    void filtersIngredientsBySearchAndTaxonomy();
    void filtersFormsAndUnits();
};

void ReferenceLibraryControllerTest::filtersIngredientsBySearchAndTaxonomy()
{
    MasterIngredientData flour;
    flour.id = 1;
    flour.name = QStringLiteral("Bread Flour");
    flour.category = QStringLiteral("Flour");
    flour.taxonomyNames = {QStringLiteral("Baking"), QStringLiteral("Grains")};

    MasterIngredientData berries;
    berries.id = 2;
    berries.name = QStringLiteral("Blueberries");
    berries.category = QStringLiteral("Fruit");
    berries.taxonomyNames = {QStringLiteral("Fresh")};

    ReferenceLibraryController controller;
    controller.setMasterIngredients({flour, berries});
    QCOMPARE(controller.visibleCount(), 2);
    QVERIFY(controller.primaryFilterOptions().contains(QStringLiteral("Grains")));

    controller.selectPrimaryFilter(QStringLiteral("Grains"));
    QCOMPARE(controller.visibleCount(), 1);
    QCOMPARE(controller.items().constFirst().toMap().value("title").toString(),
             QStringLiteral("Bread Flour"));

    controller.selectPrimaryFilter(QStringLiteral("Fresh"));
    QCOMPARE(controller.visibleCount(), 2); // Ingredient taxonomies use OR semantics.

    controller.setQuery(QStringLiteral("blue"));
    QCOMPARE(controller.visibleCount(), 1);
    QCOMPARE(controller.items().constFirst().toMap().value("title").toString(),
             QStringLiteral("Blueberries"));
}

void ReferenceLibraryControllerTest::filtersFormsAndUnits()
{
    BakingFormData round;
    round.id = 1;
    round.name = QStringLiteral("Round Pan");
    round.shape = QStringLiteral("Round");
    round.volumeMl = 2000.0;
    round.hasDiameter = true;
    round.diameterCm = 22.0;

    BakingFormData loaf;
    loaf.id = 2;
    loaf.name = QStringLiteral("Loaf Pan");
    loaf.shape = QStringLiteral("Loaf");

    MeasurementUnitData gram;
    gram.id = 1;
    gram.name = QStringLiteral("gram");
    gram.abbreviation = QStringLiteral("g");
    gram.physicalEntity = QStringLiteral("Weight");
    gram.toBaseFactor = 1.0;

    MeasurementUnitData ounce;
    ounce.id = 2;
    ounce.name = QStringLiteral("ounce");
    ounce.abbreviation = QStringLiteral("oz");
    ounce.physicalEntity = QStringLiteral("Weight");
    ounce.toBaseFactor = 28.3495;

    ReferenceLibraryController controller;
    controller.setBakingForms({round, loaf});
    controller.showSection(QStringLiteral("forms"));
    controller.selectPrimaryFilter(QStringLiteral("Round"));
    QCOMPARE(controller.visibleCount(), 1);
    QVERIFY(controller.items().constFirst().toMap()
                .value("detailPrimary").toString().contains(QStringLiteral("22")));

    controller.setMeasurementUnits({gram, ounce});
    controller.showSection(QStringLiteral("units"));
    controller.selectPrimaryFilter(QStringLiteral("Weight"));
    controller.selectSecondaryFilter(QStringLiteral("Imperial"));
    QCOMPARE(controller.visibleCount(), 1);
    QCOMPARE(controller.items().constFirst().toMap().value("subtitle").toString(),
             QStringLiteral("oz"));
}

QTEST_APPLESS_MAIN(ReferenceLibraryControllerTest)

#include "reference_library_controller_test.moc"
