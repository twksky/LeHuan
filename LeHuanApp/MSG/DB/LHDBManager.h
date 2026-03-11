//
//  FMDatabase.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import <Foundation/Foundation.h>
#import "FMDB/FMDB.h"

NS_ASSUME_NONNULL_BEGIN

@interface LHDBManager : NSObject

@property(nonatomic, strong, readonly) FMDatabase *database;

@property(strong,nonatomic)FMDatabaseQueue *miyanDataQ;

+ (instancetype)shared;

- (void)lh_db_query_UnreadMesssageListSuccessBlock:(void (^)(int)) successBlock;

- (void)lh_db_query_ChatMessageDeListSuccessBlock:(void (^)(NSArray <LHMessageModel *> *)) successBlock;

- (void)lh_db_query_ChatMessageDeListModelWithuid:(int)uid successBlock:(void (^)(LHMessageModel *)) successBlock;

- (void)lh_db_query_MesssageByuid:(int)uid LimitFunc:(NSUInteger)limit offset:(NSUInteger)offset successBlock:(void (^)(NSMutableArray <LHMessageModel *> *)) successBlock;

- (void)lh_db_insertModelFunc:(LHMessageModel *)model withuid:(int)uid successBlock:(void (^)(void)) successBlock;

- (void)lh_db_updateToListModel:(LHMessageModel *)model withuid:(int)uid successBlock:(void (^)(void)) successBlock;

- (void)lh_db_updateToModel:(LHMessageModel *)model successBlock:(void (^)(void)) successBlock;

- (void)lh_db_deleteToModel:(LHMessageModel *)model withuid:(int)uid installListModel:(LHMessageModel *)listModel successBlock:(void (^)(void)) successBlock;

@end

NS_ASSUME_NONNULL_END
