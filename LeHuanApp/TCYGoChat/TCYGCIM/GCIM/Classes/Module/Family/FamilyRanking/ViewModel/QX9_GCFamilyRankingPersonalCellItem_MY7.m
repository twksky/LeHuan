//
//  GCFamilyRankingPersonalCellItem.m
//  GCIM
//
//  Created by HuanZheng on 2022/3/3.
//

#import "QX9_GCFamilyRankingPersonalCellItem_MY7.h"

@implementation QX9_GCFamilyRankingPersonalCellItem_MY7


- (NSString *)valueTitle {
    if (self.isCharmType) {
        return @"魅力指数";
    }
    return @"土豪指数";
}
@end
