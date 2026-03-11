//
//  QX9_GCCallRightView_MY7.h
//  GCRtc
//
//  Created by Apple on 2023/7/8.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCallRightView_MY7 : UIView

@property (nonatomic, copy) void(^rightHandler)(NSInteger index);

@property (nonatomic, assign) int64_t userId;

@end

NS_ASSUME_NONNULL_END
