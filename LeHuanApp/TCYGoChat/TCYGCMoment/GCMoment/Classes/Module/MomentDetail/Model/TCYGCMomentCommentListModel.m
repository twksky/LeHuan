//
//  GCMomentCommentListModel.m
//  GCMoment
//
//  Created by HuanZheng on 2022/2/16.
//

#import "TCYGCMomentCommentListModel.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCMomentCommentModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([QX9_GCMomentCommentModel_MY7 new], commentId): @"id",
    };
}

@end

@implementation TCYGCMomentCommentListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCMomentCommentListModel new], items): QX9_GCMomentCommentModel_MY7.class,
    };
}

@end

@implementation GCMomentAddCommentModel

@end
