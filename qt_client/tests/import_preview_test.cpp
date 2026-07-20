// SPDX-License-Identifier: GPL-3.0-only

#include "import_bundle_loader.h"
#include "import_preview.h"

#include <QtTest>

class ImportPreviewTest final : public QObject
{
    Q_OBJECT

private slots:
    void reportsCountsCreationsNormalizationAndConflicts();
};

void ImportPreviewTest::reportsCountsCreationsNormalizationAndConflicts()
{
    const QString root = QStringLiteral(RECIPE_SOURCE_ROOT);
    const auto loaded = ImportBundleLoader::load(
        QDir(root).filePath(QStringLiteral("imports/recipes.jsonl")));
    QVERIFY2(loaded, qPrintable(loaded.error));

    ImportReferenceData references;
    references.recipes.append(RecipeSummaryData{
        .id = 41,
        .name = QStringLiteral("Amazing Chocolate Bread"),
    });
    for (const QString &abbreviation : {QStringLiteral("pc"), QStringLiteral("cup"),
                                        QStringLiteral("tsp"), QStringLiteral("tbsp"),
                                        QStringLiteral("dl"), QStringLiteral("g"),
                                        QStringLiteral("oz")}) {
        references.units.append(MeasurementUnitData{
            .name = abbreviation,
            .abbreviation = abbreviation,
        });
    }
    references.categories.append(TaxonomyNodeData{
        .kind = TaxonomyKind::Category,
        .name = QStringLiteral("Bread"),
    });
    references.masterIngredients.append(MasterIngredientData{
        .id = 7,
        .name = QStringLiteral("Salt"),
    });

    const ImportPreviewData preview = buildImportPreview(*loaded.prepared, references);
    QCOMPARE(preview.recipeNames.size(), 3);
    QCOMPARE(preview.ingredientSetCount, 5);
    QCOMPARE(preview.ingredientCount, 31);
    QCOMPARE(preview.instructionCount, 20);
    QCOMPARE(preview.mediaCount, 8);
    QCOMPARE(preview.conflicts.size(), 1);
    QCOMPARE(preview.conflicts.first().existingId, 41);
    QCOMPARE(preview.conflicts.first().incomingName,
             QStringLiteral("Amazing Chocolate Bread"));
    QVERIFY(preview.normalizedUnits.contains(QStringLiteral("count -> pc")));
    QVERIFY(preview.normalizedUnits.contains(QStringLiteral("stick -> pc")));
    QVERIFY(preview.unresolvedUnits.isEmpty());
    QVERIFY(preview.categoriesToCreate.contains(QStringLiteral("Cake")));
    QVERIFY(preview.masterIngredientsToCreate.contains(QStringLiteral("Butter")));
    QVERIFY(preview.canImport);
}

QTEST_GUILESS_MAIN(ImportPreviewTest)

#include "import_preview_test.moc"
