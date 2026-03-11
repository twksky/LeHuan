//
//  GCApi+Home.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  首页模块接口

#import "TCYGCApi.h"
#import "GCHomeFilterModel.h"
@class GCHomeTVFileModel;

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCHomeIndexType) {
    GCHomeIndexTypeNone = 0,// 未曾处理过
    GCHomeIndexTypeRecommend = 1,// 推荐
    GCHomeIndexTypeNearby = 2,// 附近
};

@interface TCYGCApi (Home)

/// 获取首页搜索条件
- (void)getHomeFilterList;

/// 更改首页搜索条件
- (void)setHomeFilterListWithModel:(GCHomeFilterModel *)model;

/// 账号搜索用户
- (void)setHomeFilterWithAccount:(NSString *)account;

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
-(void)getHomeListWithType:(GCHomeIndexType)type limit:(int32_t)limit offset:(int32_t)offset latitude:(CGFloat)latitude longitude:(CGFloat)longitude;

/*!
 * @brief 首页列表发起心动
 *
 * @param userId   对方用户id
 */
-(void)setHomeListLikeUserWithUserId:(int64_t)userId;

/*!
 * @brief 获取http的token（h5交互需要）
 *
 */
-(void)getHttpToken;

/// 获取分享链接的token
/// @param contentId 内容id
/// @param shareTokenType token类型
- (void)getShareTokenWithId:(int64_t)contentId shareTokenType:(GCShareTokenType)shareTokenType;

/*!
 * @brief 更新定位(经纬度)
 *
 * @param latitude            纬度
 * @param longitude            经度
 * @param province   省份
 * @param city  城市
 */
-(void)setUpdateLocationWithLongitude:(CGFloat)longitude latitude:(CGFloat)latitude province:(NSString *)province city:(NSString *)city;


/*!
 * @brief 版本更新检查
 */
-(void)getVersionCheck;


/// 获取电视墙json资源
- (void)downloadTVWallResourceCompletionHandler:(void (^)(NSMutableArray<GCHomeTVFileModel *> * filesArr))completionHandler;


// 设置缘分推荐开关
- (void)setFateRecommendSwitch:(int32_t)open;


// 获取缘分开关状态
- (void)getFateGetSwitchStatus;

//获取缘分推荐
- (void)getFateRecommendQuery;



// 获取首冲活动
- (void)getFirstRechargeInfo:(void (^)(MWResponseModel *response))completionHandler;

// 获取TVWall数据
- (void)requestTVWall;


// 用户列表搜索
- (void)requestUserSearch:(NSString *)keyword
                     skip:(int32_t)skip
                     size:(int32_t)size;


@end



