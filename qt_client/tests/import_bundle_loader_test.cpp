// SPDX-License-Identifier: GPL-3.0-only

#include "import_bundle_loader.h"

#include <QtCore/private/qzipwriter_p.h>
#include <QtTest>

#include <QDirIterator>
#include <QFile>
#include <QTemporaryDir>

class ImportBundleLoaderTest final : public QObject
{
    Q_OBJECT

private slots:
    void parsesCheckedInJsonAndJsonLines();
    void loadsSecureZipAndKeepsMediaAlive();
    void rejectsParentTraversal();
};

void ImportBundleLoaderTest::parsesCheckedInJsonAndJsonLines()
{
    const QString root = QStringLiteral(RECIPE_SOURCE_ROOT);
    const auto single = ImportBundleLoader::load(
        QDir(root).filePath(QStringLiteral("imports/recipes/gingerbread.json")));
    QVERIFY2(single, qPrintable(single.error));
    QCOMPARE(single.prepared->recipes.size(), 1);
    QCOMPARE(single.prepared->recipes.first().name, QStringLiteral("Gingerbread"));
    QCOMPARE(single.prepared->recipes.first().ingredients().size(), 13);
    QCOMPARE(single.prepared->recipes.first().effectiveCategories(),
             QStringList({QStringLiteral("Baking"), QStringLiteral("Cake")}));
    QCOMPARE(single.prepared->unitMapping.normalize(QStringLiteral("sticks")).abbreviation,
             QStringLiteral("pc"));

    const auto jsonLines = ImportBundleLoader::load(
        QDir(root).filePath(QStringLiteral("imports/recipes.jsonl")));
    QVERIFY2(jsonLines, qPrintable(jsonLines.error));
    QCOMPARE(jsonLines.prepared->recipes.size(), 3);
    QCOMPARE(jsonLines.prepared->recipes.at(2).sourceIndex, 2);
    QVERIFY(resolveImportMediaPath(jsonLines.prepared->recipes.first(),
                                   QStringLiteral("../outside.jpg")).isEmpty());
}

void ImportBundleLoaderTest::loadsSecureZipAndKeepsMediaAlive()
{
    const QString sourceRoot = QStringLiteral(RECIPE_SOURCE_ROOT);
    const QString imports = QDir(sourceRoot).filePath(QStringLiteral("imports"));
    QTemporaryDir output;
    QVERIFY(output.isValid());
    const QString archivePath = QDir(output.path()).filePath(QStringLiteral("sample.zip"));
    QZipWriter writer(archivePath);
    writer.setCompressionPolicy(QZipWriter::AutoCompress);

    const QStringList roots{
        QDir(imports).filePath(QStringLiteral("recipes.jsonl")),
        QDir(imports).filePath(QStringLiteral("unit-mapping.json")),
    };
    for (const QString &source : roots) {
        QFile file(source);
        QVERIFY(file.open(QIODevice::ReadOnly));
        writer.addFile(QFileInfo(source).fileName(), file.readAll());
    }
    QDirIterator images(QDir(imports).filePath(QStringLiteral("images")),
                        QDir::Files, QDirIterator::Subdirectories);
    while (images.hasNext()) {
        const QString source = images.next();
        QFile file(source);
        QVERIFY(file.open(QIODevice::ReadOnly));
        writer.addFile(QDir(imports).relativeFilePath(source), file.readAll());
    }
    writer.close();
    QCOMPARE(writer.status(), QZipWriter::NoError);

    QString workspacePath;
    {
        const auto loaded = ImportBundleLoader::load(archivePath);
        QVERIFY2(loaded, qPrintable(loaded.error));
        QCOMPARE(loaded.prepared->recipes.size(), 3);
        int mediaCount = 0;
        for (const auto &recipe : loaded.prepared->recipes) {
            mediaCount += recipe.media.size();
            for (const auto &media : recipe.media)
                QVERIFY(QFileInfo(resolveImportMediaPath(recipe, media.file)).isFile());
        }
        QCOMPARE(mediaCount, 8);
        workspacePath = loaded.prepared->workspace->path();
        QVERIFY(QFileInfo::exists(workspacePath));
    }
    QVERIFY(!QFileInfo::exists(workspacePath));
}

void ImportBundleLoaderTest::rejectsParentTraversal()
{
    QTemporaryDir output;
    QVERIFY(output.isValid());
    const QString archivePath = QDir(output.path()).filePath(QStringLiteral("unsafe.zip"));
    QFile archive(archivePath);
    QVERIFY(archive.open(QIODevice::WriteOnly));
    // QZipWriter sanitizes names, so use a fixed archive whose entry is
    // deliberately named ../recipes.json.
    archive.write(QByteArray::fromBase64(
        "UEsDBBQAAAAAAOKM81zEaCX0EQAAABEAAAAPAAAALi4vcmVjaXBlcy5qc29ueyJuYW1l"
        "IjoiVW5zYWZlIn1QSwECFAAUAAAAAADijPNcxGgl9BEAAAARAAAADwAAAAAAAAAAAAAAAA"
        "AAAAAALi4vcmVjaXBlcy5qc29uUEsFBgAAAAABAAEAPQAAAD4AAAAAAA=="));
    archive.close();

    const auto loaded = ImportBundleLoader::load(archivePath);
    QVERIFY(!loaded);
    QVERIFY2(!loaded.error.isEmpty(), qPrintable(loaded.error));
}

QTEST_GUILESS_MAIN(ImportBundleLoaderTest)

#include "import_bundle_loader_test.moc"
