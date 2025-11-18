#include "croute_reactor.h"
#include "croute.pb.h"
#include "mysql.h"

class StoreReport
{
public:
    StoreReport();
    
    void store(croute::ReportStatusRequest &req);
private:
    MYSQL _db_conn;
};

void *store_main(void*);
