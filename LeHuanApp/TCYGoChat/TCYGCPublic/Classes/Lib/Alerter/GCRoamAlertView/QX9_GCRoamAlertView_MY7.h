//
//  GCRoamAlertView.h
//  AFBrowser
//
//  Created by Apple on 2023/4/24.
//

#import <UIKit/UIKit.h>
#import "GCUserRoamModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoamAlertView_MY7 : UIView

@property (nonatomic, copy) void(^closeAction)(NSInteger index);

- (void)uploadRoamView:(GCUserRoamModel *)roam;

@end

NS_ASSUME_NONNULL_END
