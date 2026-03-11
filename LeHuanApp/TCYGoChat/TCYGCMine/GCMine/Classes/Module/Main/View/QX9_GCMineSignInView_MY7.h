//
//  GCMineSignInView.h
//  GCMine
//
//  Created by mac on 2022/8/29.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMineSignInView_MY7 : UIView

@property (copy, nonatomic) void(^signButtonClick)(void);

// 加载数据
- (void)attachData:(id)data;

@end

NS_ASSUME_NONNULL_END
