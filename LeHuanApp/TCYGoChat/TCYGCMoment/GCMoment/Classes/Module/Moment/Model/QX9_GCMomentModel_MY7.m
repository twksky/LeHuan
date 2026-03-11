//
//  GCMomentModel.m
//  Pods
//
//  Created by HuanZheng on 2022/2/10.
//

#import "QX9_GCMomentModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCMomentModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([QX9_GCMomentModel_MY7 new], momentId): @"id",
    };
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCMomentModel_MY7 new], pictures): GCPhotoModel.class,
    };
}

@end


@implementation TCYGCMomentSignatureModel

@end

@implementation GCMomentListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCMomentListModel new], items): QX9_GCMomentModel_MY7.class,
    };
}

@end
