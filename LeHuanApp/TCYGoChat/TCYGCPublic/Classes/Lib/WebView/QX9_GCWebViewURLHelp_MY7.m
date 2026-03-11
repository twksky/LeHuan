//
//  GCWebViewURLHelp.m
//  GCPublic
//
//  Created by pst on 2022/5/27.
//

#import "QX9_GCWebViewURLHelp_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCPlistInfo_MY7.h>

@implementation QX9_GCWebViewURLHelp_MY7

#pragma mark - 排行榜榜单相关
// 获取排行榜URL
/// @param type 榜单类型
/// @param secondIndex 二级tab索引 1 开始
+(NSString *)getRankWebUrlWithType:(GCRankingType)type secondIndex:(GCRankingSecTabType)secondIndex{
    NSString *resultUrl = @"";
    resultUrl = [NSString stringWithFormat:@"%@/rank",GCBaseH5Url];// 首页
    NSString *typeStr = [self getTypeStrWithType:type];
    if (typeStr.length > 0 && secondIndex > 0) {
        resultUrl =  [NSString stringWithFormat:@"%@/rank%@%@",GCBaseH5Url,typeStr,(secondIndex > 0)?[NSString stringWithFormat:@"?type=%d",(int)secondIndex]:nil];
    }
    return resultUrl;
}
/// 通过类型获取 类型字符串
/// @param type 类型
+ (NSString *)getTypeStrWithType:(GCRankingType)type {
   
    switch (type) {
        case GCRankingTypeLove:
        {
            return @"/love";
        }
            break;
        case GCRankingTypeGod:
        {
            return @"/god";
        }
            break;
        case GCRankingTypeWealth:
        {
            return @"/wealth";
        }
            break;
        case GCRankingTypeIdo:
        {
            return @"/ido";
        }
            break;
        case GCRankingTypeFamily:
        {
            return @"/family";
        }
            break;
        case GCRankingTypeCharm:
        {
            return @"/charm";
        }
            break;
        case GCRankingTypeVoice:
        {
            return @"/voice";
        }
            break;
            
        default:
            
            break;
    }
    
    return nil;
}

#pragma mark - 帮助与反馈相关
/// 获取帮助与反馈具体问题地址（具体问题地址：${baseUrl}/help/list/分类id/?id=具体问题id&title=(编码后的分类标题)）
/// @param type 页面类型
/// @param questionId 具体问题id：（传：0: 默认在该分类首页）
/// 文档参照服务端表：gc_qa_list 和 gc_qa_type
+(NSString *)getHelpUrlWithType:(GCMineHelpType)type questionId:(int32_t)questionId{
    NSString *resultUrl = [NSString stringWithFormat:@"%@/help",GCBaseH5Url];// 帮助反馈首页
    NSString *quesId = questionId == 0 ? @"" : [NSString stringWithFormat:@"%d",questionId];
    switch (type) {
            // 帮助反馈首页
        case GCMineHelpTypeHome:
        {
            resultUrl = [NSString stringWithFormat:@"%@/help",GCBaseH5Url];;
        }
            break;
            // 聊天相关
        case GCMineHelpTypeChat:
        {
            resultUrl = [NSString stringWithFormat:@"%@/help/list/%d?id=%@&title=%@",GCBaseH5Url,1,quesId,[NSString gc_URLEncodedString:@"聊天相关"]];
        }
            break;
            // 账号问题
        case GCMineHelpTypeAccount:
        {
            resultUrl = [NSString stringWithFormat:@"%@/help/list/%d?id=%@&title=%@",GCBaseH5Url,2,quesId,[NSString gc_URLEncodedString:@"账号问题"]];
        }
            break;
            // 金币问题
        case GCMineHelpTypeCoin:
        {
            resultUrl = [NSString stringWithFormat:@"%@/help/list/%d?id=%@&title=%@",GCBaseH5Url,3,quesId,[NSString gc_URLEncodedString:@"金币问题"]];
        }
            break;
            // 积分问题
        case GCMineHelpTypePoint:
        {
            resultUrl = [NSString stringWithFormat:@"%@/help/list/%d?id=%@&title=%@",GCBaseH5Url,4,quesId,[NSString gc_URLEncodedString:@"积分问题"]];
        }
            break;
            // 认证相关
        case GCMineHelpTypeVerify:
        {
            resultUrl = [NSString stringWithFormat:@"%@/help/list/%d?id=%@&title=%@",GCBaseH5Url,5,quesId,[NSString gc_URLEncodedString:@"认证相关"]];
        }
            break;
            // 更多问题
        case GCMineHelpTypeMore:
        {
            resultUrl = [NSString stringWithFormat:@"%@/help/list/%d?id=%@&title=%@",GCBaseH5Url,6,quesId,[NSString gc_URLEncodedString:@"更多问题"]];
        }
            break;
        case GCMineHelpTypeAirdrop:
        {
            resultUrl = [NSString stringWithFormat:@"%@/help/list/%d?id=%@&title=%@",GCBaseH5Url,7,quesId,[NSString gc_URLEncodedString:@"空投问题"]];
        }
            break;
            
        default:
        {
            
        }
            break;
    }
    return resultUrl;
}

#pragma mark - 用户协议地址相关
/// 获取协议地址
/// @param type 类型
+(NSString *)getProtocalUrlWithType:(GCAppProtocalType)type{
    
    NSString *resultUrl = nil;
    if(type == GCAppProtocalTypeUserPolicy || type == GCAppProtocalTypeSecretPolicy){
        resultUrl = [NSString stringWithFormat:@"%@/agreement/%d?appId=%ld&package=%@",GCBaseH5Url,(int)type,(long)kAppId,kPackageId];
    }else{
        resultUrl = [NSString stringWithFormat:@"%@/agreement/%d",GCBaseH5Url,(int)type];
    }
    
    
    if(!MWCache.user){
        resultUrl = [resultUrl stringByAppendingString:@"&notLogged=ture"];
    }

    


    return resultUrl;
}
+(NSString *)getWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_tab:(NSInteger)wish_tab pos:(int)pos{
    NSString *resultUrl = @"";
    switch (type) {
        case GCWebUrlTypeWish:
        {
            //打开心愿单
            resultUrl = [NSString stringWithFormat:@"%@/interaction/wishlist?target_id=%lld&bgColor=transparent&pos=%d",GCBaseH5Url,uid,pos];
           // resultUrl = [NSString stringWithFormat:@"%@/tv/wall",GCBaseH5Url];
        }
            break;
        default:
            break;
    }
    return resultUrl;
}
+(NSString *)getWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_tab:(NSInteger)wish_tab{
    NSString *resultUrl = @"";
    switch (type) {
        case GCWebUrlTypeWish:
        {
            //打开心愿单
            resultUrl = [NSString stringWithFormat:@"%@/interaction/wishlist?target_id=%lld&bgColor=transparent",GCBaseH5Url,uid];
           // resultUrl = [NSString stringWithFormat:@"%@/tv/wall",GCBaseH5Url];
        }
            break;
        default:
            break;
    }
    return resultUrl;
}
+(NSString *)getFullWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_tab:(NSInteger)wish_tab{
    NSString *resultUrl = @"";
    switch (type) {
        case GCWebUrlTypeWish:
        {
            //打开心愿单
            resultUrl = [NSString stringWithFormat:@"%@/interaction/wishlist?target_id=%lld&bgColor=customize",GCBaseH5Url,uid];
           // resultUrl = [NSString stringWithFormat:@"%@/tv/wall",GCBaseH5Url];
        }
            break;
        default:
            break;
    }
    return resultUrl;
}
+(NSString *)getFullWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_id:(int)wish_id wish_tab:(int)wish_tab{
    NSString *resultUrl = @"";
    switch (type) {
        case GCWebUrlTypeWish:
        {
            //打开心愿单
            resultUrl = [NSString stringWithFormat:@"%@/interaction/wishlist?target_id=%lld&bgColor=customize&wish_id=%d&wish_tab=%d",GCBaseH5Url,uid,wish_id,wish_tab];
           // resultUrl = [NSString stringWithFormat:@"%@/tv/wall",GCBaseH5Url];
        }
            break;
        default:
            break;
    }
    return resultUrl;
}
+(NSString *)getFullWebUrlWithType:(GCWebUrlType)type uid:(int64_t)uid wish_tab:(NSInteger)wish_tab pos:(int)pos{
    NSString *resultUrl = @"";
    switch (type) {
        case GCWebUrlTypeWish:
        {
            //打开心愿单
            resultUrl = [NSString stringWithFormat:@"%@/interaction/wishlist?target_id=%lld&bgColor=customize&pos=%d&",GCBaseH5Url,uid,pos];
           // resultUrl = [NSString stringWithFormat:@"%@/tv/wall",GCBaseH5Url];
        }
            break;
        default:
            break;
    }
    return resultUrl;
}

#pragma mark - 其他地址
/// 获取地址
/// @param type 类型
+(NSString *)getWebUrlWithType:(GCWebUrlType)type{
    NSString *resultUrl = @"";
    switch (type) {
            ///<电视墙
        case GCWebUrlTypeTVWall:
        {
            resultUrl = [NSString stringWithFormat:@"%@/tv/wall",GCBaseH5Url];
        }
            break;
            ///<分享邀请
        case GCWebUrlTypeShareInvite:
        {
            resultUrl = [NSString stringWithFormat:@"%@/share/invite",GCBaseH5Url];
           // resultUrl = [NSString stringWithFormat:@"%@/tv/wall",GCBaseH5Url];
        }
            break;
        case GCWebUrlTypeWish:
        {
            MWToast.showMsg(@"用错方法了");
            //interaction/wishlist?target_id=%lld&bgColor=transparent
            return @"";
        }
            break;
            ///<提现
        case GCWebUrlTypeCashout:
        {
            resultUrl = [NSString stringWithFormat:@"%@/cashout",GCBaseH5Url];
        }
            break;
            ///<积分商城
        case GCWebUrlTypeIntergral:
        {
            resultUrl = [NSString stringWithFormat:@"%@/intergral", GCBaseH5Url];
        }
            break;
            ///<分享二维码
        case GCWebUrlTypeShareUser:
        {
            resultUrl =  [NSString stringWithFormat:@"%@/share/user",GCBaseH5Url];
           
        }
            break;
            ///<分享链接地址动态
        case GCWebUrlTypeMoment:
        {
            resultUrl = [NSString stringWithFormat:@"%@/share/moment/",GCBaseH5Url];
        }
            break;
            ///<<分享链接地址家族
        case GCWebUrlTypeFamily:
        {
            resultUrl = [NSString stringWithFormat:@"%@/share/group/",GCBaseH5Url];
        }
            break;
            ///<分享链接地址用户
        case GCWebUrlTypeUser:
        {
            resultUrl = [NSString  stringWithFormat:@"%@/share/user/",GCBaseH5Url];
           
        }
            break;
        ///< 打开推送通知帮助文档
        case GCWebUrlTypeNotifyGuide:
        {
            resultUrl = [NSString  stringWithFormat:@"%@/help/guide?brand=apple",GCBaseH5Url];
        }
            break;
        ///< 打开亲密度说明页
        case GCWebUrlTypeIntimacyDesc:
        {
            resultUrl = [NSString  stringWithFormat:@"%@/rule",GCBaseH5Url];
        }
            break;
            ///< 打开亲密度说明页
        case GCWebUrlTypeTVList:
        {
            resultUrl = [NSString  stringWithFormat:@"%@/tv/list",GCBaseH5Url];
        }
            break;
            
        case GCWebUrlTypeIncomeData:{
            resultUrl = [NSString  stringWithFormat:@"%@/cashout/incomeDetail",GCBaseH5Url];
        }
            break;
            
        case GCWebUrlTypeActiveData:{
            resultUrl = [NSString  stringWithFormat:@"%@/cashout/activeDetail",GCBaseH5Url];
        }
            break;
            
        case giftHouse:{
            resultUrl = [NSString  stringWithFormat:@"%@/statement?type=giftHouse",GCBaseH5Url];
        }
            break;
        case giftRankings:{
            resultUrl = [NSString  stringWithFormat:@"%@/statement?type=giftRankings",GCBaseH5Url];
        }
            break;
        case burnAfterReading:{
            resultUrl = [NSString  stringWithFormat:@"%@/statement?type=burnAfterReading",GCBaseH5Url];
        }
            break;
            
        default:
            break;
    }
    
    return resultUrl;
}
@end
