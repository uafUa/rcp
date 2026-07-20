// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "recipe_types.h"

#include <QObject>
#include <QSet>
#include <QVariantList>
#include <QtQmlIntegration/qqmlintegration.h>

class TaxonomyController : public QObject
{
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QString type READ type NOTIFY changed)
    Q_PROPERTY(QString title READ title NOTIFY changed)
    Q_PROPERTY(QVariantList items READ items NOTIFY changed)
    Q_PROPERTY(bool loading READ loading NOTIFY changed)
    Q_PROPERTY(bool busy READ busy NOTIFY changed)
    Q_PROPERTY(bool hasError READ hasError NOTIFY changed)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY changed)
    Q_PROPERTY(QString statusMessage READ statusMessage NOTIFY changed)
    Q_PROPERTY(int nodeCount READ nodeCount NOTIFY changed)

public:
    explicit TaxonomyController(QObject *parent = nullptr);

    QString type() const;
    QString title() const;
    QVariantList items() const;
    bool loading() const;
    bool busy() const;
    bool hasError() const;
    QString errorMessage() const;
    QString statusMessage() const;
    int nodeCount() const;

    Q_INVOKABLE void showType(const QString &type);
    Q_INVOKABLE void reload();
    Q_INVOKABLE void toggleExpanded(qint64 id);
    Q_INVOKABLE void createNode(const QString &name,
                                const QString &description,
                                qint64 parentId);
    Q_INVOKABLE void renameNode(qint64 id, const QString &name);
    Q_INVOKABLE QVariantList moveParentOptions(qint64 id) const;
    Q_INVOKABLE void moveNode(qint64 id, qint64 parentId);
    Q_INVOKABLE void deleteNode(qint64 id);

    void setNodes(TaxonomyKind kind, const QList<TaxonomyNodeData> &nodes);
    void setLoadError(TaxonomyKind kind, const QString &message);
    void completeMutation(TaxonomyKind kind, const QString &action);
    void setMutationError(TaxonomyKind kind, const QString &message);
    void invalidate();

signals:
    void changed();
    void loadRequested(TaxonomyKind kind);
    void createRequested(const TaxonomyNodeData &node);
    void updateRequested(const TaxonomyNodeData &node);
    void moveRequested(TaxonomyKind kind, qint64 id,
                       std::optional<qint64> newParentId);
    void deleteRequested(TaxonomyKind kind, qint64 id);

private:
    static QString normalizedType(const QString &type);
    static TaxonomyKind kindForType(const QString &type);
    static int recursiveCount(const QList<TaxonomyNodeData> &nodes);
    static const TaxonomyNodeData *findNode(
        const QList<TaxonomyNodeData> &nodes, qint64 id);
    static void collectIds(const TaxonomyNodeData &node, QSet<qint64> &ids);
    void appendRows(const QList<TaxonomyNodeData> &nodes, int depth,
                    QVariantList &rows) const;
    void appendParentOptions(const QList<TaxonomyNodeData> &nodes, int depth,
                             const QSet<qint64> &excluded,
                             QVariantList &rows) const;
    QList<TaxonomyNodeData> &nodesFor(TaxonomyKind kind);
    const QList<TaxonomyNodeData> &nodesFor(TaxonomyKind kind) const;
    bool &loadedFor(TaxonomyKind kind);
    bool loadedFor(TaxonomyKind kind) const;
    TaxonomyKind currentKind() const;
    void requestCurrentType();

    QString m_type = QStringLiteral("categories");
    QList<TaxonomyNodeData> m_categories;
    QList<TaxonomyNodeData> m_ingredients;
    QList<TaxonomyNodeData> m_tags;
    QSet<qint64> m_collapsedIds;
    QString m_errorMessage;
    QString m_statusMessage;
    bool m_categoriesLoaded = false;
    bool m_ingredientsLoaded = false;
    bool m_tagsLoaded = false;
    bool m_loading = false;
    bool m_busy = false;
};
