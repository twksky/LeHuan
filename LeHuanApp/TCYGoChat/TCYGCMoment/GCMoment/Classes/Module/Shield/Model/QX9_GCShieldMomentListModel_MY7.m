//
//  GCShieldMomentListModel.m
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/28.
//

#import "QX9_GCShieldMomentListModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCShieldMomentListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{ GCKeyPath(QX9_GCShieldMomentListModel_MY7.new,items) : [GCShieldMomentItem class],
    };
}

@end


@implementation TCYGCShieldMomentItem



@end
