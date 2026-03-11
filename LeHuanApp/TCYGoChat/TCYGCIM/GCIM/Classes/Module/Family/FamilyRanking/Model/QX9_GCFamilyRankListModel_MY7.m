//
//  GCFamilyRankListModel.m
//  Pods
//
//  Created by HuanZheng on 2022/3/5.
//

#import "QX9_GCFamilyRankListModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCReqFamilyRankListModel_MY7

@end

@implementation QX9_GCFamilyRankModel_MY7

@end

@implementation QX9_GCFamilyRankListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCFamilyRankListModel_MY7 new], items): QX9_GCFamilyRankModel_MY7.class,
    };
}

@end
