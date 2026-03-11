//
//  GCReqPublishMomentModel.m
//  Pods
//
//  Created by HuanZheng on 2022/2/13.
//

#import "QX9_GCReqPublishMomentModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCReqPublishMomentModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCReqPublishMomentModel_MY7 new], pictures): GCPhotoModel.class,
    };
}

@end
