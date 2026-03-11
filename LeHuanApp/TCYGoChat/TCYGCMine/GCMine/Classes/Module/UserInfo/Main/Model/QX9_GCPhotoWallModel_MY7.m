//
//  GCPhotoWallModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/17.
//

#import "QX9_GCPhotoWallModel_MY7.h"

@implementation QX9_GCPhotoWallModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"list" : [QX9_GCAlbumPhotoModel_MY7 class],
    };
}

@end
