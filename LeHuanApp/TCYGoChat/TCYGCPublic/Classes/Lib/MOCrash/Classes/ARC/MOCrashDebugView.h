//
//  MOCrashDebugView.h
//  MOCrash
//
//  Created by MOiMac on 2021/7/27.
//

#import <UIKit/UIKit.h>


@interface MOCrashDebugView : UIView

+ (instancetype _Nonnull )sharedDebugView;

- (void)addErrorInfo:(NSDictionary *_Nonnull)errorInfo;

@end

