//
//  GCUserSignView.h
//  GCPublic
//
//  Created by xqh on 2022/3/4.
//
// 用户 GCSignView 合集。 性别年龄-土豪（男）or魅力（女）等级 -  贵族（有or无）


#import <UIKit/UIKit.h>
#if __has_include(<GCPublic/QX9_GCSignView_MY7.h>)
#import <GCPublic/QX9_GCSignView_MY7.h>
#else
#import "QX9_GCSignView_MY7.h"
#endif

@class GCUserModel;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserSignView_MY7 : UIView

- (void)attachData:(GCUserModel *)user;

@end

NS_ASSUME_NONNULL_END
