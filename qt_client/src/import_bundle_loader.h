// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "import_types.h"

struct ImportLoadResult
{
    QSharedPointer<PreparedImportData> prepared;
    QString error;

    explicit operator bool() const { return prepared && error.isEmpty(); }
};

class ImportBundleLoader
{
public:
    static ImportLoadResult load(const QString &path,
                                 const QString &displayPath = {});
};
