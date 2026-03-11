//
//  GCBannerListModel.m
//  AFBrowser
//
//  Created by Yufei on 2022/3/3.
//

#import "GCBannerListModel.h"

@implementation GCBannerListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"banners" : [GCBannerItem class],
    };
}

@end

@implementation GCBannerItem

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"bannerId" : @"id",
    };
}

@end
