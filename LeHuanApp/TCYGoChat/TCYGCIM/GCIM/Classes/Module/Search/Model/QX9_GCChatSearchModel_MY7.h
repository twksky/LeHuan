//
//  GCChatSearchModel.h
//  GCIM
//
//  Created by xqh on 2022/1/25.
//
// 消息-搜索-模型

#import <Foundation/Foundation.h>
#import <GCPublic/GCDataSource.h>

typedef NS_ENUM(NSUInteger, GCChatSearchType) {
    GCChatSearchTypeNone = 0,//空
    GCChatSearchTypeMesage,//聊天记录
    GCChatSearchTypeFriend,//联系人
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSearchModel_MY7 : NSObject

///搜索类型
@property (nonatomic, assign) GCChatSearchType type;

@property (nonatomic, strong) GCUserModel *user;

@property (nonatomic, strong) GCMessage *message;

@end

NS_ASSUME_NONNULL_END
