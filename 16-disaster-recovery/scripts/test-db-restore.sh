#!/bin/bash
TEST_DB="test_restore_$(date +%Y%m%d)"
LOG_FILE="/var/log/db-restore-test.log"
echo "$(date): Starting DB restore test" >> $LOG_FILE

sudo -u postgres createdb $TEST_DB
if sudo -u postgres pg_restore -d $TEST_DB /backup/mydb.dump >> $LOG_FILE 2>&1; then
    COUNT=$(sudo -u postgres psql -t -A -d $TEST_DB -c "SELECT COUNT(*) FROM users;")
    echo "OK: Database restored successfully (users count: $COUNT)" >> $LOG_FILE
else
    echo "FAILED: Database restore failed" >> $LOG_FILE
fi

sudo -u postgres dropdb $TEST_DB
echo "$(date): DB restore test finished" >> $LOG_FILE
