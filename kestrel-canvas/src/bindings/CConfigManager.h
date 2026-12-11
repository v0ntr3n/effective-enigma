#pragma once

#include "compat/Axmol226Compat.h"
#include "sqlite3.h"

#include <cstddef>
#include <list>
#include <map>
#include <string>
#include <unordered_map>
#include <vector>

class CConfigurationManager;

class CTable {
public:
    CTable(sqlite3* db, const std::string& dbPath, const std::string& tableName,
           const std::string& dbFile = "", CConfigurationManager* owner = nullptr);
    CTable(sqlite3* db, const std::string& dbPath, const std::string& dbAlias,
           const std::string& tableName, bool needAttach);
    virtual ~CTable();

    bool init();
    void finalizeStatements();
    void detachDbKeepPath();
    void setDbPathDetached(const std::string& dbPath);
    bool rebind(sqlite3* db, const std::string& dbPath);
    void release() {}

    cocos2d::CCArray* getRowById(const std::string& id);
    cocos2d::CCArray* getColName();
    cocos2d::CCArray* getColumnName() { return getColName(); }
    cocos2d::CCArray* getIdsByConditionStr(const std::string& condition);

    const std::string& dbPath() const { return m_dbPath; }
    const std::string& dbFile() const { return m_dbFile; }
    const std::string& tableName() const { return m_tableName; }

    static std::string buildReadOnlyUri(const std::string& path);

private:
    bool ensureDbOpen(bool requireByIdStmt);

    sqlite3*               m_db = nullptr;
    sqlite3_stmt*          m_stmtById = nullptr;
    CConfigurationManager* m_owner = nullptr;
    std::string            m_dbPath;
    std::string            m_dbFile;
    std::string            m_tableName;
};

class CConfigurationManager {
public:
    static constexpr int         kMainCacheSizeKiB     = -2048;
    static constexpr int         kAttachedCacheSizeKiB = -64;
    static constexpr std::size_t kMaxOpenDbs           = 32;

    static CConfigurationManager* sharedConfigurationManager(bool reload = false);

    CConfigurationManager();
    virtual ~CConfigurationManager();

    bool init();
    bool reload();
    void closeAllDbs();
    void releaseMemory();
    CTable* getTable(const std::string& dbFile, const std::string& tableName);
    std::string getDbFile(const std::string& dbFile);
    std::size_t openDbCount() const { return m_dbs.size(); }

private:
    friend class CTable;

    sqlite3* openOrGetDb(const std::string& normalizedPath);
    void touchDb(const std::string& normalizedPath);
    void evictIdleDbsIfNeeded(std::size_t maxOpen, const std::string& protectedPath = {});

    std::map<std::string, sqlite3*>                              m_dbs;
    std::list<std::string>                                       m_dbLru;
    std::unordered_map<std::string, std::list<std::string>::iterator> m_dbLruIndex;
    std::map<std::string, CTable*>                               m_tables;
    std::vector<CTable*>                                         m_ownedTables;
};
