//
//  FMDatabase.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import <FMDB/FMDatabase.h>


#define kMiMsgListTable @"miMsgListTable"

#define kMiMsgTable @"miMsgTable"

#define kMiMsgRecordTable @"miMsgRecordTable"

@interface LHDBManager()

@end

static LHDBManager *manager = nil;

@implementation LHDBManager

+ (instancetype)shared{
    
//    NSLog(@"s数据库");
    
    static dispatch_once_t onceObjc;

    dispatch_once(&onceObjc, ^{
        if (!manager) {
            manager = [[self alloc]init];

        }
    });
    return manager;
}

- (FMDatabaseQueue *)miyanDataQ {

    if (2502) {
        if (_miyanDataQ == nil)
        {
            NSString *uid = [NSString stringWithFormat:@"%zd",2502];
            NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject]stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.sqlite", uid]];
            NSLog(@"数据库沙盒地址:%@",path);
            _miyanDataQ = [FMDatabaseQueue databaseQueueWithPath:path];
            [manager createTable];
        }
    }else{
        _miyanDataQ = nil;
    }
    return _miyanDataQ;
}

- (void)createTable
{
    NSString *sql = [NSString stringWithFormat:@"CREATE TABLE IF NOT EXISTS %@(id INTEGER default(0) PRIMARY KEY AUTOINCREMENT,model TEXT default(''),uid INTEGER default(0),time FLOAT default(0));", kMiMsgRecordTable];
    
    [self.miyanDataQ inDatabase:^(FMDatabase *database) {
        
        if ([database open]) {
            if ([database executeUpdate:sql]) {
                
            }else{
                
            }
            [database close];
        } else {
            
        }
    }];
    
    NSString *sql2 = [NSString stringWithFormat:@"CREATE TABLE IF NOT EXISTS %@(id INTEGER default(0) PRIMARY KEY AUTOINCREMENT,model TEXT default(''),uid INTEGER default(0),msgId TEXT default(''));", kMiMsgTable];
    
    [self.miyanDataQ inDatabase:^(FMDatabase *database) {
        
        if ([database open]) {
            if ([database executeUpdate:sql2]) {
                
            }else{
                
            }
            [database close];
        } else {
            
        }
    }];
    
    NSString *sql3 = [NSString stringWithFormat:@"CREATE TABLE IF NOT EXISTS %@(model TEXT default(''),uid INTEGER default(0),time FLOAT default(0),CONSTRAINT id PRIMARY KEY (uid));", kMiMsgListTable];
    
    [self.miyanDataQ inDatabase:^(FMDatabase *database) {
        
        if ([database open]) {
            if ([database executeUpdate:sql3]) {
                
            }else{
                
            }
            [database close];
        } else {
            
        }
    }];
}

- (void)lh_db_query_UnreadMesssageListSuccessBlock:(void (^)(int)) successBlock{
    NSMutableArray  *arrayM = [NSMutableArray array];
    NSString *selectSql = [NSString stringWithFormat:@"SELECT * FROM %@",
                           kMiMsgListTable
                           ];
    [self.miyanDataQ inDatabase:^(FMDatabase *db) {
        
        if ([db open]) {
            
            FMResultSet *resultSet = [db executeQuery:selectSql];
            
            while ([resultSet next]) {
                LHMessageModel *model = [LHMessageModel yy_modelWithJSON:[[resultSet stringForColumn:@"model"] lh_b_64_decoStringAct]];
                [arrayM addObject:model];
            }
        }
        
        [db close];
        
        if (successBlock) {
            
            int unR = 0;
            
            for (LHMessageModel *mmmm in arrayM) {
                unR += mmmm.unRead;
            }
            
            successBlock(unR);
        }
    }];
}

- (void)lh_db_query_ChatMessageDeListSuccessBlock:(void (^)(NSArray<LHMessageModel *> *))successBlock{
    
    NSMutableArray  *arrayM = [NSMutableArray array];
    NSString *selectSql = [NSString stringWithFormat:@"SELECT * FROM %@ ORDER BY %@ DESC",
                           kMiMsgListTable,
                           @"time"
                           ];
    [self.miyanDataQ inDatabase:^(FMDatabase *db) {
        
        if ([db open]) {
            
            FMResultSet *resultSet = [db executeQuery:selectSql];
            
            while ([resultSet next]) {
                LHMessageModel *model = [LHMessageModel yy_modelWithJSON:[[resultSet stringForColumn:@"model"] lh_b_64_decoStringAct]];
                [arrayM addObject:model];
            }
        }
        
        [db close];
        
        if (successBlock) {
//            successBlock([[arrayM reverseObjectEnumerator] allObjects]);
//            dispatch_main_async_safe(^{
            successBlock(arrayM);
//            }
        }
    }];

}

#pragma mark 消息
- (void)lh_db_query_MesssageByuid:(int)uid LimitFunc:(NSUInteger)limit offset:(NSUInteger)offset successBlock:(void (^)(NSMutableArray<LHMessageModel *> *))successBlock{
    
    NSMutableArray  *arrayM = [NSMutableArray array];
    NSString *selectSql = [NSString stringWithFormat:@"SELECT * FROM %@ WHERE uid = '%zd' ORDER BY id DESC LIMIT %zd OFFSET %zd",
                           kMiMsgTable,
                           uid,
                           limit,
                           offset
                           ];
    [self.miyanDataQ inDatabase:^(FMDatabase *db) {

        if ([db open]) {

            FMResultSet *resultSet = [db executeQuery:selectSql];

            while ([resultSet next]) {
                LHMessageModel *model = [LHMessageModel yy_modelWithJSON:[[resultSet stringForColumn:@"model"] lh_b_64_decoStringAct]];
                [arrayM addObject:model];
            }
        }

        [db close];

    }];
    
    if (successBlock) {
        successBlock(arrayM);
    }
}

- (void)lh_db_query_ChatMessageDeListModelWithuid:(int)uid successBlock:(void (^)(LHMessageModel *))successBlock;{
    __block LHMessageModel *mm = [LHMessageModel new];
    NSString *selectSql = [NSString stringWithFormat:@"SELECT * FROM %@ WHERE uid = '%zd'",
                           kMiMsgListTable,
                           uid
                           ];
    [self.miyanDataQ inDatabase:^(FMDatabase *db) {
        
        if ([db open]) {
            
            FMResultSet *resultSet = [db executeQuery:selectSql];
            
            while ([resultSet next]) {
                mm = [LHMessageModel yy_modelWithJSON:[[resultSet stringForColumn:@"model"] lh_b_64_decoStringAct]];
                
            }
        }
        
        [db close];

    }];
    if (successBlock) {
        successBlock(mm);
    }
}

- (void)lh_db_insertModelFunc:(LHMessageModel *)model withuid:(int)uid successBlock:(void (^)(void)) successBlock{
    
    NSString *sql = [NSString stringWithFormat:@"REPLACE INTO %@(uid,model,time) VALUES('%zd','%@','%lld');",
                     kMiMsgListTable,
                     uid,
                     [[model yy_modelToJSONString] ner_base64],
                     model.sendTime
                     ];
    
    NSString *sql2 = [NSString stringWithFormat:@"INSERT INTO %@(msgId,uid,model) VALUES('%@','%zd','%@');",
                      kMiMsgTable,
                      model.msgId,
                      uid,
                      [[model yy_modelToJSONString] ner_base64]
                      ];
    
    [self.miyanDataQ inDatabase:^(FMDatabase *db) {
        
        if ([db open]) {
            
            [db executeUpdate:sql];
            [db executeUpdate:sql2];
        }
        
        [db close];
    }];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if (successBlock) {
            successBlock();
        }
    });
}

- (void)lh_db_updateToListModel:(LHMessageModel *)model withuid:(int)uid successBlock:(void (^)(void)) successBlock{
    NSString *sql = [NSString stringWithFormat:@"UPDATE %@ SET model = '%@' WHERE uid = '%zd'",
                     kMiMsgListTable,
                     [[model yy_modelToJSONString] ner_base64],
                     uid
                     ];
    
    [self.miyanDataQ inDatabase:^(FMDatabase *db) {
        
        if ([db open]) {
            
            [db executeUpdate:sql];
        }
        [db close];
    }];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if (successBlock) {
            successBlock();
        }
    });
}

- (void)lh_db_updateToModel:(LHMessageModel *)model successBlock:(void (^)(void))successBlock{
    
    NSString *sql = [NSString stringWithFormat:@"UPDATE %@ SET model = '%@' WHERE msgId = '%@'",
                                    kMiMsgTable,
                                    [[model yy_modelToJSONString] ner_base64],
                                    model.msgId
                                    ];
    
    [self.miyanDataQ inDatabase:^(FMDatabase *db) {
        
        if ([db open]) {
            
            [db executeUpdate:sql];
        }
        [db close];
    }];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if (successBlock) {
            successBlock();
        }
    });
}

- (void)lh_db_deleteToModel:(LHMessageModel *)model withuid:(int)uid installListModel:(LHMessageModel *)listModel successBlock:(void (^)(void)) successBlock{
    NSString *sql = [NSString stringWithFormat:@"DELETE FROM %@ WHERE msgId = '%@'",
                                    kMiMsgTable,
                                    model.msgId
                                    ];
    
    NSString *sql2 = [NSString stringWithFormat:@"REPLACE INTO %@(uid ,model,time) VALUES('%zd','%@','%lld');",
                     kMiMsgListTable,
                     uid,
                     [[listModel yy_modelToJSONString] ner_base64],
                      model.sendTime
                     ];
    
    [self.miyanDataQ inDatabase:^(FMDatabase *db) {
        
        if ([db open]) {
            
            [db executeUpdate:sql];
            if (listModel) {
                [db executeUpdate:sql2];
            }
            
        }
        [db close];
    }];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if (successBlock) {
            successBlock();
        }
    });
}

@end
