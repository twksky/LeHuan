//
//  GCApi+Home.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCApi+Home.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCVersionCheckModel.h>
#import <GCPublic/GCHomeTVFileModel.h>
#import <GCPublic/QX9_GCDevice_MY7.h>
#import <GCPublic/GCRechargeModel.h>
#import "QX9_GCPlistInfo_MY7.h"

@implementation TCYGCApi (Home)

/// 获取首页搜索条件
- (void)getHomeFilterList{
    [[self makeReqOp:(GCReqOp_GetHomeFilterIndexSearch)] SOCKET];
}
/// 更改首页搜索条件
- (void)setHomeFilterListWithModel:(GCHomeFilterModel *)model{
    
    NSDictionary * param = @{
        @"gender" : @(model.gender),
        @"realAuth" : @(model.realAuth),
        @"minAge" : @(model.minAge),
        @"maxAge" : @(model.maxAge),
        @"province" : NoneNullString(model.province),
        @"city" : NoneNullString(model.city),
        @"latitude" : @(model.latitude),
        @"longitude" : @(model.longitude),
        @"education" : @(model.education),
        @"income" : @(model.income),
        @"house" : @(model.house),
        @"car" : @(model.car),
        @"hometownProvince" : NoneNullString(model.hometownProvince),
        @"hometownCity" : NoneNullString(model.hometownCity),
        @"minHeight" : @(model.minHeight),
        @"maxHeight" : @(model.maxHeight),
        @"minWeight" : @(model.minWeight),
        @"maxWeight" : @(model.maxWeight),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_SetHomeFilterIndexSearch)] SOCKET];
}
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
    if (offset == 0) {
        [GCApi.new syncGiftConfig];
        [GCApi.new getMessageQuestionList];
    }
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
            
            MWToast.showMsg(response.msg);
        }
        
    }]makeWillFailureHandler:^(MWResponseModel *response) {
            // 拉黑，发tip
            if (response.code == GCResponseCodeFailedSendMsg_Block) {
                [GCApi createAndSendLocalNormalSystemMessageWithText:response.msg conversationId:userId conversationType:GCConversationTypeChat];
            }
        }] SOCKET];
    
}
/*!
 * @brief 获取http的token（h5交互需要）
 *
 */
-(void)getHttpToken{
    NSDictionary * param = @{
       // @"deviceId" : NoneNullString(MWCache.deviceToken),
        @"deviceId" : [QX9_GCDevice_MY7 qxReportSDKUID],
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_HttpJsToken)] SOCKET];
}

/// 获取分享链接的token
/// @param contentId 内容id
/// @param shareTokenType token类型
- (void)getShareTokenWithId:(int64_t)contentId shareTokenType:(GCShareTokenType)shareTokenType {
    NSDictionary *param = @{
        @"id": @(contentId),
        @"st": @(shareTokenType),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_ShareToken] SOCKET];
}
/*!
 * @brief 更新定位(经纬度)
 *
 * @param latitude            纬度
 * @param longitude            经度
 * @param province   省份
 * @param city  城市
 */
-(void)setUpdateLocationWithLongitude:(CGFloat)longitude latitude:(CGFloat)latitude province:(NSString *)province city:(NSString *)city{
    
    // 去掉省
    if (province.length > 0) {
        province = [NSString gc_subStringWithFullString:province LastString:@"省"];
    }
    // 去掉市
    if (city.length > 0) {
        city = [NSString gc_subStringWithFullString:city LastString:@"市"];
    }
    NSDictionary * param = @{
        @"latitude" : @(latitude),
        @"longitude" : @(longitude),
        @"province" : NoneNullString(province),
        @"city" : NoneNullString(city),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_UpdateLocation)] SOCKET];
}

/*!
 * @brief 版本更新检查
 */
-(void)getVersionCheck{
    NSString *inner = [NSString gc_innerVersion];
    NSDictionary * param = @{
        @"clientType" : @(2),// iOS是2，安卓1
        @"innerVersion" : @([inner intValue]),
        @"appId" : @(kAppId),
    };
    [[[[[[self makeParameters:param] makeDataClass:GCVersionCheckModel.class] makeReqDependency:(MWApiReqDependencySocketUntilConnected)] makeWillSuccessHandler:^(MWResponseModel *response) {
        GCVersionCheckModel *model = response.data;
        MWCache.curVersionStatus = model.curVersion.auditStatus;
    }] makeReqOp:(GCReqOp_VersionCheck)] SOCKET];
}

/// 获取电视墙json资源
- (void)downloadTVWallResourceCompletionHandler:(void (^)(NSMutableArray<GCHomeTVFileModel *> * filesArr))completionHandler{
//    WeakSelf(self);
    [[[[[self makeUrl:@"/index/tv_animation"]makeDataClass:GCHomeTVFileItemsModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        
        /*
        if (response.isSuccess) {
            GCHomeTVFileItemsModel *listModel = response.data;
            dispatch_group_t group = dispatch_group_create();
            for (int i = 0; i < listModel.items.count; i++) {
                dispatch_group_enter(group);
                GCHomeTVFileModel *model = listModel.items[i];
                GCLog(@"%@",model.fileUrl);
                // downloadService内部是有顾虑本地已经下载的数据，so，每次直接全部下载
                [GoChat.downloadService downloadTVJsonFileWithUrl:NoneNullString(model.fileUrl) completion:^(NSString *path, NSError *error) {
                    
                    dispatch_group_leave(group);
                }];
            }
            dispatch_group_notify(group, dispatch_get_main_queue(), ^{
                GCLog(@"下载完成");
                MWCache.tVFileItemsModel = listModel.items;
                !completionHandler ?: completionHandler(MWCache.tVFileItemsModel);
            });
            
        }
        else{
            !completionHandler ?: completionHandler([NSMutableArray new]);
        }
     */
        
        
        
            if (response.isSuccess) {
                GCHomeTVFileItemsModel *listModel = response.data;
                // 过虑需要下载的json文件
                NSMutableArray *needDownloadArr = [NSMutableArray arrayWithArray:listModel.items];
                NSMutableArray *cacheArr = MWCache.tVFileItemsModel.count ? MWCache.tVFileItemsModel : [NSMutableArray new];
                for (GCHomeTVFileModel *netModel in listModel.items) {
                    for (GCHomeTVFileModel *cacheModel in cacheArr) {
                        if (netModel.fileId == cacheModel.fileId) {
                            [needDownloadArr removeObject:netModel];
                        }
                    }
                }
                // 下载本地不存在的文件
                NSMutableArray *downLoadArr = [NSMutableArray new];
                dispatch_group_t group = dispatch_group_create();
                for (int i = 0; i < needDownloadArr.count; i++) {
                    dispatch_group_enter(group);
                    __block GCHomeTVFileModel *model = needDownloadArr[i];
                    [GoChat.downloadService downloadTVJsonFileWithUrl:NoneNullString(model.fileUrl) completion:^(NSString *path, NSError *error) {
                        
                        [downLoadArr addObject:model];
                        dispatch_group_leave(group);
                    }];
                }
                dispatch_group_notify(group, dispatch_get_main_queue(), ^{
                    GCLog(@"下载完成");
                    // 已有的本地缓存
                    NSMutableArray *hasArr = MWCache.tVFileItemsModel.count ? MWCache.tVFileItemsModel : [NSMutableArray new];;
                    if (downLoadArr.count) {
                        [hasArr addObjectsFromArray:downLoadArr];
                    }
                    MWCache.tVFileItemsModel = hasArr;
                    !completionHandler ?: completionHandler(hasArr);
                });
                
            }
            else{
                !completionHandler ?: completionHandler([NSMutableArray new]);
            }
         
    }]makeHudOption:MWProgressHudOptionNone]GET]  ;
}



// 缘分推荐开关
- (void)setFateRecommendSwitch:(int32_t)open
{
    NSDictionary * param = @{
        @"switch" : [NSNumber numberWithBool:open],
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_FateRecommendSwitch)] SOCKET];
}


// 获取缘分开关状态
- (void)getFateGetSwitchStatus
{
    [[self makeReqOp:(GCReqOp_FateGetSwitchStatus)] SOCKET];
    
}


//获取缘分推荐
- (void)getFateRecommendQuery
{
//    [[self makeReqOp:(GCReqOp_FateRecommendQuery)] SOCKET];
}

// 获取首冲活动
- (void)getFirstRechargeInfo:(void (^)(MWResponseModel *response))completionHandler
{
   
    [[[[self makeDataClass:GCRechargeModel.class] makeCompletionHandler:^(MWResponseModel *response) {

        if(!response.isSuccess){
                if(completionHandler){
                    completionHandler(response);
                }
                return;
            }
            GCRechargeModel *rechargeData = (GCRechargeModel*)response.data;
            MWCache.firstRecharge = rechargeData.isFirst;
          
            if(completionHandler){
                completionHandler(response);
            }
    }]makeReqOp:GCReqOp_FirstRecharge] SOCKET] ;
   
}


// 获取TVWall数据
- (void)requestTVWall
{
    [[self makeReqOp:(GCReqOp_TVWall)] SOCKET];
}


// 用户列表搜索
// 用户列表搜索
- (void)requestUserSearch:(NSString *)keyword
                     skip:(int32_t)skip
                     size:(int32_t)size{
    NSDictionary * param = @{
        @"keyword" : keyword,
        @"skip": @(skip),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_UserSearch)] SOCKET];
}

@end
