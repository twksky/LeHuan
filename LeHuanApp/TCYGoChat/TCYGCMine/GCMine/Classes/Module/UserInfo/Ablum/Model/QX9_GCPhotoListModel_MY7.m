//
//  GCPhotoListModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/15.
//

#import "QX9_GCPhotoListModel_MY7.h"

@implementation QX9_GCPhotoListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"list" : [QX9_GCAlbumPhotoModel_MY7 class],
    };
}

@end
