//
//  QX9_GCExampleVideoShowAlertView_MY7.h
//  GCMine
//
//  Created by Apple on 2023/6/2.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCExampleVideoShowAlertView_MY7 : UIView

/// 取消回调
@property (nonatomic, copy) void(^cancelHandler)(void);

+ (void)showExmpleVideo:(NSString *)url pic:( NSString * _Nullable)pic;
+ (void)showExmplePic:(NSString *)pic;

@end

NS_ASSUME_NONNULL_END
