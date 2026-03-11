//
//  GCMomentPraiseListModel.m
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//

#import "QX9_GCMomentPraiseListModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCMomentPraiseModel_MY7

@end

@implementation QX9_GCMomentPraiseListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCMomentPraiseListModel_MY7 new], items): QX9_GCMomentPraiseModel_MY7.class,
    };
}

@end
