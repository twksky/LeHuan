//
//  QX9_GCHomeHeaderView_MY7.h
//  GCHome
//
//  Created by Apple on 2024/3/27.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeHeaderView_MY7 : UIView
@property (nonatomic, copy) void(^tvWallHandler)(BOOL hiddenTv);

@property (nonatomic, copy) void(^searchHandler)(void);
- (CGFloat)headerViewH:(BOOL)hiddenTv;
- (void)reloadFreeCardData;
@end

NS_ASSUME_NONNULL_END
