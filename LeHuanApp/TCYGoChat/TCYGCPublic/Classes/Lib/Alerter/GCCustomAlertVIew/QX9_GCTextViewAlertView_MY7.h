//
//  GCTextViewAlertView.h
//  GCPublic
//
//  Created by xqh on 2022/2/22.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCTextViewAlertView_MY7 : UIView

@property (nonatomic, copy) void(^okHandle)(NSString *text);
@property (nonatomic, copy) void(^cancelhandle)(void);


- (instancetype)initWithMsg:(NSString *)msg;

@end

NS_ASSUME_NONNULL_END
