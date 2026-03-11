//
//  GCApi+Home.h
//  GCPublic
//
//  Created by apple on 2022/1/12.
//
//  首页模块接口

#import "GCApi.h"
#import "GCHomeFilterModel.h"
@class GCHomeTVFileModel;

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCHomeIndexType) {
    GCHomeIndexTypeNone = 0,// 未曾处理过
    GCHomeIndexTypeRecommend = 1,// 推荐
    GCHomeIndexTypeNearby = 2,// 附近
};

@interface GCApi (Home)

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

/*!
 * @brief 版本更新检查
 */
-(void)getVersionCheck;

// 获取首冲活动
- (void)getFirstRechargeInfo:(void (^)(MWResponseModel *response))completionHandler;


// 用户列表搜索
- (void)requestUserSearch:(NSString *)keyword
                     skip:(int32_t)skip
                     size:(int32_t)size;


@end



