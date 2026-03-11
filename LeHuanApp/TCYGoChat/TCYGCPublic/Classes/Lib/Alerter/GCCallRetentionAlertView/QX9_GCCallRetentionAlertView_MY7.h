//
//  QX9_GCCallRetentionAlertView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/11/25.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCallRetentionAlertView_MY7 : UIView
@property (nonatomic, copy)void(^btnHandler)(NSInteger index);

//+ (void)showAlertView:(void(^)(NSInteger index))handler;

+ (void)showAlertView:(void(^)(NSInteger index))handler
           withImgUrl:(NSString *)url;
@end

NS_ASSUME_NONNULL_END
