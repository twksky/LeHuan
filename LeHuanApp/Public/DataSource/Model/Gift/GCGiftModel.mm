//
//  GCGiftModel.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/24.
//

#import "GCGiftModel.h"
#import "GCPublic.h"
#import "GCDataBase.h"

#import "Model+WCDB.h"

@implementation GCGiftModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([GCGiftModel new], gId): @"id",
        GCKeyPath([GCGiftModel new], intimacyProportion) : @"intimacy",
    };
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"realGift" : [GCGiftModel class]};
}

- (id)archivedWCTValue {

    return [self yy_modelToJSONString];
}

+ (WCTColumnType)columnTypeForWCDB {

    return WCTColumnTypeString;    // 类型为String
}

+ (instancetype)unarchiveWithWCTValue:(WCTValue *)value {

    return value ? [GCGiftModel yy_modelWithJSON:value] : nil;
}

#pragma mark - 数据库WCDB相关

WCDB_IMPLEMENTATION(GCGiftModel)
WCDB_PRIMARY(GCGiftModel, gId)

WCDB_SYNTHESIZE(GCGiftModel, gId);
WCDB_SYNTHESIZE(GCGiftModel, category);
WCDB_SYNTHESIZE(GCGiftModel, bagType);
WCDB_SYNTHESIZE(GCGiftModel, type);
WCDB_SYNTHESIZE(GCGiftModel, name);
WCDB_SYNTHESIZE(GCGiftModel, staticSrc);
WCDB_SYNTHESIZE(GCGiftModel, dynamicSrc);
WCDB_SYNTHESIZE(GCGiftModel, coin);
WCDB_SYNTHESIZE(GCGiftModel, point);
WCDB_SYNTHESIZE(GCGiftModel, updateTime);
WCDB_SYNTHESIZE(GCGiftModel, rank);
WCDB_SYNTHESIZE(GCGiftModel, intimacyProportion);
WCDB_SYNTHESIZE(GCGiftModel, format);
WCDB_SYNTHESIZE(GCGiftModel, exParam);
WCDB_SYNTHESIZE(GCGiftModel, status);
WCDB_SYNTHESIZE(GCGiftModel, bagNum);


WCDB_INDEX(GCGiftModel, "_gId", gId);
WCDB_INDEX(GCGiftModel, "_type", type);
WCDB_INDEX(GCGiftModel, "_bagType", bagType);

@end

@implementation GCGiftGroupModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([GCGiftGroupModel new], gId)       : @"id",
        GCKeyPath([GCGiftGroupModel new], groupName) : @"name",
    };
}

@end

@implementation GCGiftCountConfigModel

@end

@implementation GCGiftListModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([GCGiftListModel new], giftList)  : @"gift",
        GCKeyPath([GCGiftListModel new], groupList) : @"category",
    };
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCGiftListModel new], giftList): GCGiftModel.class,
        GCKeyPath([GCGiftListModel new], groupList): GCGiftGroupModel.class,
        GCKeyPath([GCGiftListModel new], sendConfig): GCGiftCountConfigModel.class,
    };
}

@end

@implementation GCGiftWallGiftModel

@end

@implementation GCGiftWallListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCGiftWallListModel new], gifts): GCGiftWallGiftModel.class,
    };
}

@end


@implementation GCGiftSendReqModel


+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"micUsers" : [GCGiftMicUser class]};
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"roomModel" : @"voiceRoomType",};
}

+ (GCGiftSendReqModel *)modelWithGift:(GCGiftModel *)giftModel count:(int32_t)count conversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType userIds:(NSArray *)userIds {
    
    GCGiftSendReqModel *reqModel = [GCGiftSendReqModel new];
    reqModel.giftModel = giftModel;
    reqModel.count = count > 0 ? count : 1;
    reqModel.conversationId = conversationId;
    reqModel.conversationType = conversationType;
    reqModel.userIds = userIds;
    if ((!userIds || userIds.count) && conversationType == GCConversationTypeChat) {
        reqModel.userIds = @[@(conversationId)];
    }
    
    NSMutableArray *micUsers = [NSMutableArray new];
    for (NSNumber *idNum in userIds) {
        TAUserModel *user = [GCDatabase getUserWithId:idNum.longLongValue];
        if (!user) {
            user = [[TAUserModel alloc] init];
            user.userId = idNum.longLongValue;
        }
        [micUsers addObject:[GCGiftMicUser modelWithUser:user]];
    }
    reqModel.micUsers = micUsers.copy;
    reqModel.bagType = giftModel.bagType;
    reqModel.comment = @"";
    reqModel.rank = giftModel.rank;
    reqModel.combo = 1;
    

    return reqModel;
}

@end


@implementation GCGiftMicUser

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"gift" : [GCGiftModel class]};
}

+ (GCGiftMicUser *)modelWithUser:(TAUserModel *)user {
    GCGiftMicUser *micUser = [[GCGiftMicUser alloc] init];
    micUser.pos = (int32_t)user.micId;
    micUser.userId = user.userId;
    micUser.nickname = user.nickname;
    
    return micUser;
}

- (NSString *)nickname {
    if (!_nickname.length && _userId != 0) {
        TAUserModel *user = [GCDatabase getUserWithId:_userId];
        _nickname = user.disPlayName;
    }
    return _nickname;
}

@end
