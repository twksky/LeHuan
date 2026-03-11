//
//  GCRankingListViewController.h
//  GCHome
//
//  Created by 麦迪逊 on 2022/1/12.
//
//  排行榜 控制器(webview)
#import "GCBaseViewController.h"
#import <GCPublic/GCPublic.h>
/*
 恩爱榜${baseUrl}/rank/love?type=value   （ value:1、2、3、4代表下面的tab子项）
 女神榜${baseUrl}/rank/god?type=value     （ value:1、2、3、4代表下面的tab子项）
 富豪榜${baseUrl}/rank/wealth?type=value  （ value:1、2、3、4代表下面的tab子项）
 男神榜${baseUrl}/rank/ido?type=value  （ value:1、2、3、4代表下面的tab子项）
 家族榜${baseUrl}/rank/family?type=value  （ value:1、2、3、4代表下面的tab子项）
 魅力榜${baseUrl}/rank/charm?type=value  （ value:1、2、3、4代表下面的tab子项）
  ${baseUrl}/rank/voice?type=value  （ value:1、2、3、4代表下面的tab子项）
 */

@interface QX9_GCRankingListViewController_MY7 : GCBaseViewController


/// 初始化 榜单
/// @param type 榜单类型
/// @param secIndex 二级tab索引 1 开始
- (instancetype)initWithType:(GCRankingType)type secIndex:(GCRankingSecTabType)secIndex;

@end



