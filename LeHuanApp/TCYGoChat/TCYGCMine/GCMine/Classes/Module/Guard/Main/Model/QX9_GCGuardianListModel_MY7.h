//
//  GCGuardianListModel.h
//  AFBrowser
//
//  Created by pst on 2022/2/24.
//
//  守护列表model
#import <Foundation/Foundation.h>
#import <GCPublic/GCUserDetailModel.h>
NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCGuardianListModel_MY7 : NSObject
/// 列表
@property (nonatomic, strong) NSMutableArray <GCGuardianModel *> * list;
// 下一个位置
@property (nonatomic, assign) int64_t nextPos;
// 是否有下一页
@property (nonatomic, assign) BOOL hasNext;
@end

NS_ASSUME_NONNULL_END
