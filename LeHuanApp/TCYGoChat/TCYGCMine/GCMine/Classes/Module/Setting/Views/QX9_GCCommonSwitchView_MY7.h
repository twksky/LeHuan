//
//  QX9_GCCommonSwitchView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2024/4/2.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCommonSwitchView_MY7 : UIView

//@property (nonatomic, copy)void(handler)

@property (nonatomic,copy)void(^switchHandler)(BOOL open);
@property (nonatomic, assign)BOOL isOn;

@property (nonatomic, assign)BOOL canClick;

- (void)setSwithOpen:(BOOL)open;



@end

NS_ASSUME_NONNULL_END
