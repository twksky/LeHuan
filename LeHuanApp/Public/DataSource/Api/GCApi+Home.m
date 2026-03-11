//
//  GCApi+Home.m
//  GCPublic
//
//  Created by apple on 2022/1/12.
//

#import "GCApi+Home.h"
#import "GCPublic.h"
#import "GCDataSource.h"
#import "GCVersionCheckModel.h"
#import "GCHomeTVFileModel.h"

@implementation GCApi (Home)

/// 账号搜索用户
- (void)setHomeFilterWithAccount:(NSString *)account{
    
    NSDictionary * param = @{
        @"keyword" : NoneNullString(account),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_SetHomeFilterAccount)] SOCKET];
}
/*!
 * @brief 首页列表
 *
 * @param type   列表类型
 * @param limit  分页个数限制
 * @param offset        偏移量(本地已有数据个数)
 * //附近的人才使用经纬度
 * @param latitude            纬度
 * @param longitude            经度
 */
-(void)getHomeListWithType:(GCHomeIndexType)type limit:(int32_t)limit offset:(int32_t)offset latitude:(CGFloat)latitude longitude:(CGFloat)longitude{
    NSDictionary * param = @{
        @"t" : @(type),
        @"limit" : @(limit),
        @"offset" : @(offset),
        @"latitude" : @(latitude),
        @"longitude" : @(longitude),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GetHomeList)] SOCKET];
}
/*!
 * @brief 首页列表发起心动
 *
 * @param userId   对方用户id
 */
-(void)setHomeListLikeUserWithUserId:(int64_t)userId{
    
    NSDictionary * param = @{
        @"targetId" : @(userId),
    };
//    [[[[self makeParameters:param] makeReqOp:(GCReqOp_LikeUser)] makeWillFailureHandler:^(MWResponseModel *response) {
//        // 拉黑，发tip
//        if (response.code == GCResponseCodeFailedSendMsg_Block) {
//            [GCApi createAndSendLocalNormalSystemMessageWithText:response.msg conversationId:userId conversationType:GCConversationTypeChat];
//        }
//    }] SOCKET];
    
    [[[[[self makeParameters:param] makeReqOp:(GCReqOp_LikeUser)] makeDidSuccessHandler:^(MWResponseModel *response) {
        
        if([MWCache.user isFemale] && response.msg.length >0){
            
            [Global_lh_Current_VC.view showmsg:response.msg];
        }
        
    }]makeWillFailureHandler:^(MWResponseModel *response) {
        
    }] SOCKET];
    
}
/*!
 * @brief 获取http的token（h5交互需要）
 *
 */
-(void)getHttpToken{
    NSDictionary * param = @{
        @"deviceId" : @"00000"
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_HttpJsToken)] SOCKET];
}

/*!
 * @brief 版本更新检查
 */
-(void)getVersionCheck{

}

// 用户列表搜索
// 用户列表搜索
- (void)requestUserSearch:(NSString *)keyword
                     skip:(int32_t)skip
                     size:(int32_t)size{
    NSDictionary * param = @{
        @"keyword" : [NSString stringWithFormat:@"%@",keyword],
        @"skip": @(skip),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_UserSearch)] SOCKET];
}

@end
