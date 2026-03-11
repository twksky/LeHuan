//
//  MWAlerter+C.m
//  GCPublic
//
//  Created by apple on 2022/1/22.
//

#import "MWAlerter+C.h"
#import "QX9_GCOnlineSystemAlertView_MY7.h"

@implementation MWAlerter (C)

#pragma mark - 在线系统公告弹窗

/// 在线公告弹窗
+ (instancetype)alertOnlineSystemViewWithTitle:(NSString *)title
                                           msg:(NSString *)msg
                                      duration:(int32_t)duration {
    
    QX9_GCOnlineSystemAlertView_MY7 * alertV = [[QX9_GCOnlineSystemAlertView_MY7 alloc] initWithTitle:title msg:msg duration:duration];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    //    maker.style.backgroundColor = UIColor.clearColor;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
    alertV.closeAction = ^{
        [alert hide];
    };
   
    return alert;
}

@end
