//
//  GCWriteOffBottomView.h
//  GCMine
//
//  Created by pst on 2022/6/1.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCWriteOffBottomView_MY7 : UIView
//点击注销按钮回调
@property (nonatomic, copy) void(^writeOffClickActionHandler)(void);
@end

NS_ASSUME_NONNULL_END
