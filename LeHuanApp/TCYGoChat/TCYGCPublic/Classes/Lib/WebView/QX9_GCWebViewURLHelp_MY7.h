//
//  GCWebViewURLHelp.h
//  GCPublic
//
//  Created by pst on 2022/5/27.
//
//  获取网页地址工具类
#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCWebViewURLHelp_MY7 : NSObject

#pragma mark - 排行榜榜单相关
// 获取排行榜URL
/// @param type 榜单类型
/// @param secondIndex 二级tab索引 1 开始
+(NSString *)getRankWebUrlWithType:(GCRankingType)type secondIndex:(GCRankingSecTabType)secondIndex;

#pragma mark - 帮助与反馈相关
/// 获取帮助与反馈具体问题地址（具体问题地址：${baseUrl}/help/list/分类id/?id=具体问题id&title=(编码后的分类标题)）
/// @param type 页面类型
/// @param questionId 具体问题id：（传：0: 默认在该分类首页）
/// 文档参照服务端表：gc_qa_list 和 gc_qa_type
+(NSString *)getHelpUrlWithType:(GCMineHelpType)type questionId:(int32_t)questionId;

#pragma mark - 用户协议地址相关
/// 获取协议地址
/// @param type 类型
+(NSString *)getProtocalUrlWithType:(GCAppProtocalType)type;

#pragma mark - 其他地址
/// 获取地址
/// @param type 类型
+(NSString *)getWebUrlWithType:(GCWebUrlType)type;

//wish_tab 默认显示的心愿单 1=我 2=对方
+(NSString *)getWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_tab:(NSInteger)wish_tab;
+(NSString *)getFullWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_tab:(NSInteger)wish_tab;
+(NSString *)getFullWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_tab:(NSInteger)wish_tab pos:(int)pos;
+(NSString *)getFullWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_id:(int)wish_id wish_tab:(int)wish_tab;
+(NSString *)getWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_tab:(NSInteger)wish_tab pos:(int)pos;
@end

NS_ASSUME_NONNULL_END
