//
//  GCFriendDataInteractPotocol.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/28.
//
// 不同好友列表间数据交互协议

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, GCFriendInteractType) {
    GCFriendInteractTypeAttention,       //关注
    GCFriendInteractTypeCancelAttention, //取关
    GCFriendInteractTypeRemoveFans,      //粉丝
};

NS_ASSUME_NONNULL_BEGIN

@protocol GCFriendDataInteractPotocol <NSObject>

/// 数据发生变化
/// @param type 数据变化类型
/// @param model 数据
- (void)friendDataInteractType:(GCFriendInteractType)type model:(id)model;

/// 重新刷新数据
- (void)reloadAllData;

@end

NS_ASSUME_NONNULL_END
