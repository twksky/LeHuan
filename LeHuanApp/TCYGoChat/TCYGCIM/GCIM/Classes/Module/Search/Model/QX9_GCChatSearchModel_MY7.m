//
//  GCChatSearchModel.m
//  GCIM
//
//  Created by xqh on 2022/1/25.
//

#import "QX9_GCChatSearchModel_MY7.h"
#import <GCPublic/GCApi+Mine.h>
#import <GCPublic/GCDataBase.h>

@implementation QX9_GCChatSearchModel_MY7

/// 用户数据
- (GCUserModel *)user {
    if (!_user) {
        if (self.type == GCChatSearchTypeMesage && _message) {
            _user = [GCDatabase getUserWithId:_message.conversationId];
            if (!_user) {
                // 如果本地数据库也没有，则新建一个模型，然后发起请求，请求结束后通过 MWDS 进行自动更新
                _user = [GCUserModel new];
                _user.userId = _message.conversationId;
                [[GCApi new] getUserInfoDetailWithUserId:_user.userId access:NO];
            }
        }
    }
    return _user;
}


@end
