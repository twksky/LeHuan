//
//  QX9_GCIntimacyRemindAlertView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/11/29.
//

#import <UIKit/UIKit.h>
#import "QX9_GCIntimacyRemindItem_MY7.h"


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCIntimacyRemindAlertView_MY7 : UIView
@property (nonatomic, copy)void(^btnHandler)(void);

+ (void)showRemindIntimacyView:(QX9_GCIntimacyRemindItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
