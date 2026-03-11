//
//  QX9_GCHomeTVWallView_MY7.h
//  GCHome
//
//  Created by Apple on 2024/2/26.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCTVWallModel_MY7;

@interface QX9_GCHomeTVWallView_MY7 : UIView

- (void)updateWithModel:(QX9_GCTVWallModel_MY7 *)model;

+ (CGFloat)tvWallH;
@end

NS_ASSUME_NONNULL_END
