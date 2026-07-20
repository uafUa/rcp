// SPDX-License-Identifier: GPL-3.0-only

#include "import_controller.h"

#include "import_bundle_loader.h"
#include "import_preview.h"

#include <QFileInfo>
#include <QDir>
#include <QFutureWatcher>
#include <QtConcurrentRun>

#ifdef Q_OS_ANDROID
#include <QFile>
#include <QJniObject>
#include <QtCore/qcoreapplication_platform.h>
#include <unistd.h>
#endif

namespace {
constexpr qint64 maximumSelectedDocumentBytes = 512LL * 1024 * 1024;

struct ImportSourceFile
{
    QString path;
    QString displayPath;
    QSharedPointer<QTemporaryDir> workspace;
    QString error;
};

ImportSourceFile prepareSourceFile(const QUrl &url)
{
    if (url.isLocalFile()) {
        const QString path = url.toLocalFile();
        if (QFileInfo(path).size() > maximumSelectedDocumentBytes) {
            return {{}, url.toDisplayString(), {},
                    QObject::tr("The selected import is larger than the 512 MiB limit.")};
        }
        return {path, url.toDisplayString(), {}, {}};
    }

#ifdef Q_OS_ANDROID
    if (url.scheme() == QStringLiteral("content")) {
        const QJniObject context = QNativeInterface::QAndroidApplication::context();
        const QJniObject resolver = context.callObjectMethod(
            "getContentResolver", "()Landroid/content/ContentResolver;");
        const QJniObject uri = QJniObject::callStaticObjectMethod(
            "android/net/Uri", "parse", "(Ljava/lang/String;)Landroid/net/Uri;",
            QJniObject::fromString(url.toString()).object<jstring>());
        const QJniObject mode = QJniObject::fromString(QStringLiteral("r"));
        const QJniObject descriptor = resolver.callObjectMethod(
            "openFileDescriptor",
            "(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;",
            uri.object<jobject>(), mode.object<jstring>());
        if (!descriptor.isValid())
            return {{}, url.toDisplayString(), {},
                    QObject::tr("Android could not open the selected document.")};
        const int descriptorNumber = descriptor.callMethod<jint>("detachFd", "()I");
        if (descriptorNumber < 0)
            return {{}, url.toDisplayString(), {},
                    QObject::tr("Could not attach the Android document handle.")};

        QFile source;
        if (!source.open(descriptorNumber, QIODevice::ReadOnly,
                         QFileDevice::AutoCloseHandle)) {
            ::close(descriptorNumber);
            return {{}, url.toDisplayString(), {},
                    QObject::tr("Could not read the Android document handle.")};
        }
        auto workspace = QSharedPointer<QTemporaryDir>::create();
        if (!workspace->isValid())
            return {{}, url.toDisplayString(), {},
                    QObject::tr("Could not create an import workspace.")};
        QString fileName = QFileInfo(url.path()).fileName();
        if (fileName.isEmpty())
            fileName = QStringLiteral("selected-import");
        const QString outputPath = QDir(workspace->path()).filePath(fileName);
        QFile output(outputPath);
        if (!output.open(QIODevice::WriteOnly))
            return {{}, url.toDisplayString(), {}, output.errorString()};
        constexpr qsizetype blockSize = 1024 * 1024;
        qint64 copiedBytes = 0;
        while (!source.atEnd()) {
            const QByteArray bytes = source.read(blockSize);
            if (bytes.isEmpty() && source.error() != QFileDevice::NoError)
                return {{}, url.toDisplayString(), {}, source.errorString()};
            copiedBytes += bytes.size();
            if (copiedBytes > maximumSelectedDocumentBytes) {
                return {{}, url.toDisplayString(), {}, QObject::tr(
                            "The selected import is larger than the 512 MiB limit.")};
            }
            if (output.write(bytes) != bytes.size())
                return {{}, url.toDisplayString(), {}, output.errorString()};
        }
        return {outputPath, url.toDisplayString(), workspace, {}};
    }
#endif

    return {{}, url.toDisplayString(), {},
            QObject::tr("The selected document does not provide a readable local path.")};
}
}

ImportController::ImportController(QObject *parent)
    : QObject(parent)
{
}

QString ImportController::state() const { return m_state; }
bool ImportController::busy() const
{
    return m_state == QStringLiteral("loading")
        || m_state == QStringLiteral("references")
        || m_state == QStringLiteral("importing");
}
bool ImportController::hasPreview() const
{
    return m_state == QStringLiteral("preview")
        || m_state == QStringLiteral("importing")
        || m_state == QStringLiteral("complete");
}
bool ImportController::canImport() const
{
    if (m_state != QStringLiteral("preview") || !m_preview.canImport)
        return false;
    for (auto iterator = m_resolutions.cbegin(); iterator != m_resolutions.cend(); ++iterator) {
        if (iterator->action == ImportConflictAction::Rename
            && iterator->renameTo.trimmed().isEmpty())
            return false;
    }
    return true;
}
QString ImportController::fileLabel() const { return m_fileLabel; }
QString ImportController::summary() const
{
    if (!hasPreview())
        return {};
    return tr("%1 recipes, %2 ingredients, %3 steps, %4 media files")
        .arg(m_preview.recipeNames.size())
        .arg(m_preview.ingredientCount)
        .arg(m_preview.instructionCount)
        .arg(m_preview.mediaCount);
}
QVariantList ImportController::recipes() const { return m_recipeRows; }
QVariantList ImportController::conflicts() const { return m_conflictRows; }
QVariantList ImportController::creations() const { return m_creationRows; }
QStringList ImportController::warnings() const { return m_preview.warnings; }
QString ImportController::mediaPolicy() const { return policyKey(m_mediaPolicy); }
QString ImportController::progressMessage() const { return m_progressMessage; }
QString ImportController::resultMessage() const { return m_resultMessage; }
QString ImportController::errorMessage() const { return m_errorMessage; }

void ImportController::selectDocument(const QUrl &url)
{
    const quint64 generation = ++m_loadGeneration;
    m_prepared.reset();
    m_preview = {};
    m_resolutions.clear();
    m_recipeRows.clear();
    m_conflictRows.clear();
    m_creationRows.clear();
    m_fileLabel = url.toDisplayString();
    m_progressMessage = tr("Reading and validating the selected import...");
    m_resultMessage.clear();
    m_errorMessage.clear();
    setState(QStringLiteral("loading"));

    auto *watcher = new QFutureWatcher<QPair<ImportLoadResult,
                                             QSharedPointer<QTemporaryDir>>>(this);
    connect(watcher, &QFutureWatcherBase::finished, this,
            [this, generation, watcher] {
        const auto [loaded, sourceWorkspace] = watcher->result();
        watcher->deleteLater();
        if (generation != m_loadGeneration)
            return;
        if (!loaded) {
            m_errorMessage = loaded.error;
            m_progressMessage.clear();
            setState(QStringLiteral("error"));
            return;
        }
        m_prepared = loaded.prepared;
        if (!m_prepared->workspace)
            m_prepared->workspace = sourceWorkspace;
        m_fileLabel = m_prepared->displayPath;
        m_progressMessage = tr("Refreshing server references for conflict detection...");
        setState(QStringLiteral("references"));
        emit referencesRequested();
    });
    watcher->setFuture(QtConcurrent::run([url] {
        const ImportSourceFile source = prepareSourceFile(url);
        if (!source.error.isEmpty())
            return qMakePair(ImportLoadResult{{}, source.error}, source.workspace);
        return qMakePair(ImportBundleLoader::load(source.path, source.displayPath),
                         source.workspace);
    }));
}

void ImportController::setReferences(const ImportReferenceData &references)
{
    if (!m_prepared || m_state != QStringLiteral("references"))
        return;
    m_preview = buildImportPreview(*m_prepared, references);
    m_references = references;
    m_resolutions.clear();
    for (const auto &conflict : m_preview.conflicts) {
        m_resolutions.insert(conflict.id, ImportConflictResolution{
            .action = ImportConflictAction::Update,
            .renameTo = conflict.suggestedRename,
        });
    }
    m_progressMessage.clear();
    rebuildRows();
    setState(QStringLiteral("preview"));
}

void ImportController::setReferenceError(const QString &message)
{
    if (m_state != QStringLiteral("references"))
        return;
    m_errorMessage = tr("Could not load server references: %1").arg(message);
    m_progressMessage.clear();
    setState(QStringLiteral("error"));
}

void ImportController::setConflictAction(const QString &conflictId,
                                         const QString &action)
{
    auto found = m_resolutions.find(conflictId);
    if (found == m_resolutions.end() || m_state != QStringLiteral("preview"))
        return;
    if (action == QStringLiteral("skip"))
        found->action = ImportConflictAction::Skip;
    else if (action == QStringLiteral("rename"))
        found->action = ImportConflictAction::Rename;
    else
        found->action = ImportConflictAction::Update;
    rebuildRows();
    emit changed();
}

void ImportController::setConflictRename(const QString &conflictId,
                                         const QString &name)
{
    auto found = m_resolutions.find(conflictId);
    if (found == m_resolutions.end() || m_state != QStringLiteral("preview"))
        return;
    found->renameTo = name;
    rebuildRows();
    emit changed();
}

void ImportController::setMediaPolicy(const QString &policy)
{
    if (policy == QStringLiteral("skip"))
        m_mediaPolicy = ImportMediaPolicy::Skip;
    else if (policy == QStringLiteral("replace"))
        m_mediaPolicy = ImportMediaPolicy::Replace;
    else
        m_mediaPolicy = ImportMediaPolicy::Append;
    emit changed();
}

void ImportController::execute()
{
    if (!canImport() || !m_prepared)
        return;
    m_progressMessage = tr("Starting import...");
    m_resultMessage.clear();
    m_errorMessage.clear();
    setState(QStringLiteral("importing"));
    emit executionRequested(ImportExecutionPlan{
        .prepared = m_prepared,
        .references = m_references,
        .resolutions = m_resolutions,
        .mediaPolicy = m_mediaPolicy,
    });
}

void ImportController::setExecutionProgress(const QString &message)
{
    if (m_state != QStringLiteral("importing"))
        return;
    m_progressMessage = message;
    emit changed();
}

void ImportController::setExecutionResult(const ImportExecutionResult &result)
{
    if (m_state != QStringLiteral("importing"))
        return;
    m_preview.warnings.append(result.warnings);
    m_progressMessage.clear();
    m_resultMessage = tr("Created %1, updated %2, skipped %3, uploaded %4 photos.")
        .arg(result.created).arg(result.updated).arg(result.skipped)
        .arg(result.uploadedPhotos);
    setState(QStringLiteral("complete"));
}

void ImportController::setExecutionError(const QString &message)
{
    if (m_state != QStringLiteral("importing"))
        return;
    m_progressMessage.clear();
    m_errorMessage = tr("Import stopped after a server error: %1\n"
                        "Items completed before the error may already be saved.")
                         .arg(message);
    setState(QStringLiteral("error"));
}

void ImportController::clear()
{
    ++m_loadGeneration;
    m_prepared.reset();
    m_preview = {};
    m_resolutions.clear();
    m_recipeRows.clear();
    m_conflictRows.clear();
    m_creationRows.clear();
    m_fileLabel.clear();
    m_progressMessage.clear();
    m_resultMessage.clear();
    m_errorMessage.clear();
    setState(QStringLiteral("idle"));
}

void ImportController::rebuildRows()
{
    m_recipeRows.clear();
    for (const auto &recipe : m_prepared->recipes) {
        m_recipeRows.append(QVariantMap{
            {QStringLiteral("name"), recipe.name},
            {QStringLiteral("ingredients"), recipe.ingredients().size()},
            {QStringLiteral("steps"), recipe.instructions.size()},
            {QStringLiteral("media"), recipe.media.size()},
        });
    }
    m_conflictRows.clear();
    for (const auto &conflict : m_preview.conflicts) {
        const auto resolution = m_resolutions.value(conflict.id);
        m_conflictRows.append(QVariantMap{
            {QStringLiteral("conflictId"), conflict.id},
            {QStringLiteral("incomingName"), conflict.incomingName},
            {QStringLiteral("existingName"), conflict.existingName},
            {QStringLiteral("action"), actionKey(resolution.action)},
            {QStringLiteral("renameTo"), resolution.renameTo},
            {QStringLiteral("showRename"),
             resolution.action == ImportConflictAction::Rename},
        });
    }
    m_creationRows = {
        QVariantMap{{QStringLiteral("label"), tr("Recipe categories")},
                    {QStringLiteral("items"), m_preview.categoriesToCreate}},
        QVariantMap{{QStringLiteral("label"), tr("Recipe tags")},
                    {QStringLiteral("items"), m_preview.tagsToCreate}},
        QVariantMap{{QStringLiteral("label"), tr("Ingredient taxonomies")},
                    {QStringLiteral("items"), m_preview.ingredientTaxonomiesToCreate}},
        QVariantMap{{QStringLiteral("label"), tr("Master ingredients")},
                    {QStringLiteral("items"), m_preview.masterIngredientsToCreate}},
        QVariantMap{{QStringLiteral("label"), tr("Normalized units")},
                    {QStringLiteral("items"), m_preview.normalizedUnits}},
    };
}

void ImportController::setState(const QString &state)
{
    m_state = state;
    emit changed();
}

QString ImportController::actionKey(ImportConflictAction action)
{
    switch (action) {
    case ImportConflictAction::Update: return QStringLiteral("update");
    case ImportConflictAction::Skip: return QStringLiteral("skip");
    case ImportConflictAction::Rename: return QStringLiteral("rename");
    }
    return QStringLiteral("update");
}

QString ImportController::policyKey(ImportMediaPolicy policy)
{
    switch (policy) {
    case ImportMediaPolicy::Skip: return QStringLiteral("skip");
    case ImportMediaPolicy::Append: return QStringLiteral("append");
    case ImportMediaPolicy::Replace: return QStringLiteral("replace");
    }
    return QStringLiteral("append");
}
