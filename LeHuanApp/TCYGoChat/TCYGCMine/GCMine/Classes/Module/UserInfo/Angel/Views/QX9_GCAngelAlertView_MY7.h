//
//  QX9_GCAngelAlertView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/5/10.
//

#import <UIKit/UIKit.h>
#import "TCYGCUserDetailModel.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger,GCAngleAlertViewType)
{
    GCAngleAlertViewType_None, //没有守护者
    GCAngleAlertViewType_Guardian, //守护者
};

@interface QX9_GCAngelAlertView_MY7 : UIView

@property (nonatomic, copy) void(^cancelHandler)(void);

@property (nonatomic, copy) void(^enterHandler)(int64_t userId);
- (instancetype)initWithType:(GCAngleAlertViewType)type;

- (void)updateView:(GCUserDetailModel *)userDetail coin:(int64_t)coin;


@end

NS_ASSUME_NONNULL_END
