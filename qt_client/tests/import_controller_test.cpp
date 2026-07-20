// SPDX-License-Identifier: GPL-3.0-only

#include "import_controller.h"

#include <QtTest>

#include <QDir>
#include <QTemporaryFile>

class ImportControllerTest final : public QObject
{
    Q_OBJECT

private slots:
    void loadsPreviewAndTracksConflictChoices();
    void rejectsOversizedSource();
};

void ImportControllerTest::loadsPreviewAndTracksConflictChoices()
{
    ImportController controller;
    const QString path = QDir(QStringLiteral(RECIPE_SOURCE_ROOT))
                             .filePath(QStringLiteral("imports/recipes.jsonl"));
    controller.selectDocument(QUrl::fromLocalFile(path));
    QTRY_COMPARE_WITH_TIMEOUT(controller.state(), QStringLiteral("references"), 5000);

    ImportReferenceData references;
    references.recipes.append(RecipeSummaryData{
        .id = 15,
        .name = QStringLiteral("Gingerbread"),
    });
    for (const QString &unit : {QStringLiteral("pc"), QStringLiteral("cup"),
                                QStringLiteral("tsp"), QStringLiteral("tbsp"),
                                QStringLiteral("dl"), QStringLiteral("g"),
                                QStringLiteral("oz")}) {
        references.units.append(MeasurementUnitData{
            .name = unit,
            .abbreviation = unit,
        });
    }
    controller.setReferences(references);

    QCOMPARE(controller.state(), QStringLiteral("preview"));
    QCOMPARE(controller.recipes().size(), 3);
    QCOMPARE(controller.conflicts().size(), 1);
    QVERIFY(controller.canImport());
    const QVariantMap conflict = controller.conflicts().first().toMap();
    const QString conflictId = conflict.value(QStringLiteral("conflictId")).toString();
    QCOMPARE(conflict.value(QStringLiteral("action")).toString(),
             QStringLiteral("update"));

    controller.setConflictAction(conflictId, QStringLiteral("rename"));
    QVERIFY(controller.conflicts().first().toMap()
                .value(QStringLiteral("showRename")).toBool());
    controller.setConflictRename(conflictId, QString());
    QVERIFY(!controller.canImport());
    controller.setConflictRename(conflictId, QStringLiteral("Gingerbread imported"));
    QVERIFY(controller.canImport());

    controller.setMediaPolicy(QStringLiteral("replace"));
    QCOMPARE(controller.mediaPolicy(), QStringLiteral("replace"));
}

void ImportControllerTest::rejectsOversizedSource()
{
    QTemporaryFile input;
    QVERIFY(input.open());
    QVERIFY(input.resize(512LL * 1024 * 1024 + 1));
    input.close();

    ImportController controller;
    controller.selectDocument(QUrl::fromLocalFile(input.fileName()));
    QTRY_COMPARE_WITH_TIMEOUT(controller.state(), QStringLiteral("error"), 5000);
    QVERIFY(controller.errorMessage().contains(QStringLiteral("512 MiB")));
}

QTEST_GUILESS_MAIN(ImportControllerTest)

#include "import_controller_test.moc"
