// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "recipe_types.h"

#include <QAbstractListModel>
#include <QByteArray>
#include <QVector>

class RecipeListModel final : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(QStringList categories READ categories NOTIFY filterOptionsChanged)
    Q_PROPERTY(QStringList difficulties READ difficulties NOTIFY filterOptionsChanged)
    Q_PROPERTY(int sourceCount READ sourceCount NOTIFY countsChanged)
    Q_PROPERTY(int visibleCount READ visibleCount NOTIFY countsChanged)

public:
    enum Role {
        IdRole = Qt::UserRole + 1,
        NameRole,
        CategoryRole,
        DifficultyRole,
        TagsRole,
        MetaRole,
        ThumbnailSourceRole,
        HasPhotoRole,
    };
    Q_ENUM(Role)

    explicit RecipeListModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    QStringList categories() const;
    QStringList difficulties() const;
    int sourceCount() const;
    int visibleCount() const;

    void setRecipes(const QList<RecipeSummaryData> &recipes);
    void updateThumbnail(qint64 photoId, const QByteArray &bytes);

public slots:
    void setQuery(const QString &query);
    void setCategory(const QString &category);
    void setDifficulty(const QString &difficulty);
    void setStressMode(bool enabled);

signals:
    void filterOptionsChanged();
    void countsChanged();

private:
    struct SourceItem {
        RecipeSummaryData recipe;
        QString thumbnailSource;
    };

    struct VisibleItem {
        int sourceIndex = 0;
        int copyIndex = 0;
    };

    bool matches(const SourceItem &item) const;
    void rebuildVisibleItems();
    static QString dataUrlForImage(const QByteArray &bytes);

    QVector<SourceItem> m_sourceItems;
    QVector<VisibleItem> m_visibleItems;
    QStringList m_categories{QStringLiteral("All categories")};
    QStringList m_difficulties{QStringLiteral("All difficulties")};
    QString m_query;
    QString m_category;
    QString m_difficulty;
    bool m_stressMode = false;
};
