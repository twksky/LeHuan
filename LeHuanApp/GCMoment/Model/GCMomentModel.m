//
//  GCMomentModel.m
//  LeHuanApp
//
//  Created by twksky on 2025/2/25.
//

#import "GCMomentModel.h"
#import "GCPublic.h"

@implementation QX9_GCMomentCommentModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([QX9_GCMomentCommentModel_MY7 new], commentId): @"id",
    };
}

@end

@implementation GCMomentCommentListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCMomentCommentListModel new], items): QX9_GCMomentCommentModel_MY7.class,
    };
}

@end

@implementation GCMomentAddCommentModel

@end

@implementation QX9_GCMomentDetailModel_MY7

@end

@implementation QX9_GCMomentPraiseModel_MY7

@end

@implementation QX9_GCMomentPraiseListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCMomentPraiseListModel_MY7 new], items): QX9_GCMomentPraiseModel_MY7.class,
    };
}

@end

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


@implementation GCMomentSignatureModel

@end

@implementation GCMomentListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCMomentListModel new], items): QX9_GCMomentModel_MY7.class,
    };
}

@end

@implementation QX9_GCMomentNotificationModel_MY7

@end

@implementation GCMomentNotificationListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCMomentNotificationListModel new], items): QX9_GCMomentNotificationModel_MY7.class,
    };
}

@end

@implementation GCMomentNotificationMark

@end

@implementation QX9_GCReqPublishMomentModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCReqPublishMomentModel_MY7 new], pictures): GCPhotoModel.class,
    };
}

@end

@implementation QX9_GCShieldMomentListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{ GCKeyPath(QX9_GCShieldMomentListModel_MY7.new,items) : [GCShieldMomentItem class],
    };
}

@end


@implementation GCShieldMomentItem



@end
