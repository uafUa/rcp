// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "import_types.h"

#include <QObject>
#include <QUrl>
#include <QVariantList>
#include <QtQmlIntegration/qqmlintegration.h>

class ImportController : public QObject
{
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QString state READ state NOTIFY changed)
    Q_PROPERTY(bool busy READ busy NOTIFY changed)
    Q_PROPERTY(bool hasPreview READ hasPreview NOTIFY changed)
    Q_PROPERTY(bool canImport READ canImport NOTIFY changed)
    Q_PROPERTY(QString fileLabel READ fileLabel NOTIFY changed)
    Q_PROPERTY(QString summary READ summary NOTIFY changed)
    Q_PROPERTY(QVariantList recipes READ recipes NOTIFY changed)
    Q_PROPERTY(QVariantList conflicts READ conflicts NOTIFY changed)
    Q_PROPERTY(QVariantList creations READ creations NOTIFY changed)
    Q_PROPERTY(QStringList warnings READ warnings NOTIFY changed)
    Q_PROPERTY(QString mediaPolicy READ mediaPolicy NOTIFY changed)
    Q_PROPERTY(QString progressMessage READ progressMessage NOTIFY changed)
    Q_PROPERTY(QString resultMessage READ resultMessage NOTIFY changed)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY changed)

public:
    explicit ImportController(QObject *parent = nullptr);

    QString state() const;
    bool busy() const;
    bool hasPreview() const;
    bool canImport() const;
    QString fileLabel() const;
    QString summary() const;
    QVariantList recipes() const;
    QVariantList conflicts() const;
    QVariantList creations() const;
    QStringList warnings() const;
    QString mediaPolicy() const;
    QString progressMessage() const;
    QString resultMessage() const;
    QString errorMessage() const;

    Q_INVOKABLE void selectDocument(const QUrl &url);
    Q_INVOKABLE void setConflictAction(const QString &conflictId,
                                       const QString &action);
    Q_INVOKABLE void setConflictRename(const QString &conflictId,
                                       const QString &name);
    Q_INVOKABLE void setMediaPolicy(const QString &policy);
    Q_INVOKABLE void execute();
    Q_INVOKABLE void clear();

    void setReferences(const ImportReferenceData &references);
    void setReferenceError(const QString &message);
    void setExecutionProgress(const QString &message);
    void setExecutionResult(const ImportExecutionResult &result);
    void setExecutionError(const QString &message);

signals:
    void changed();
    void referencesRequested();
    void executionRequested(const ImportExecutionPlan &plan);

private:
    void rebuildRows();
    void setState(const QString &state);
    static QString actionKey(ImportConflictAction action);
    static QString policyKey(ImportMediaPolicy policy);

    QSharedPointer<PreparedImportData> m_prepared;
    ImportPreviewData m_preview;
    ImportReferenceData m_references;
    QHash<QString, ImportConflictResolution> m_resolutions;
    QVariantList m_recipeRows;
    QVariantList m_conflictRows;
    QVariantList m_creationRows;
    QString m_state = QStringLiteral("idle");
    QString m_fileLabel;
    QString m_progressMessage;
    QString m_resultMessage;
    QString m_errorMessage;
    ImportMediaPolicy m_mediaPolicy = ImportMediaPolicy::Append;
    quint64 m_loadGeneration = 0;
};
