//
//  GCRoomOnMicRequestListModel.h
//  Pods
//
//  Created by HuanZheng on 2022/6/22.
//
// 申请上麦列表model

#import <Foundation/Foundation.h>

@class GCUserModel;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomOnMicRequestUserModel_MY7: NSObject
//用户信息
@property (nonatomic, strong) GCUserModel *user;
@end

@interface QX9_GCRoomOnMicRequestListModel_MY7 : NSObject
//用户列表
@property (nonatomic, copy) NSArray<QX9_GCRoomOnMicRequestUserModel_MY7 *> *items;
//下一页位置
@property (nonatomic, assign) int64_t nextPos;
//是否存在下一页
@property (nonatomic, assign) BOOL hasNext;

@end

NS_ASSUME_NONNULL_END
