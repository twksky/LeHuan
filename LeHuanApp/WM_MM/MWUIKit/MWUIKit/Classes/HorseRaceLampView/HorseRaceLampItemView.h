//
//  HorseRaceLampItemView.h
//  AFBrowser
//
//  Created by Apple on 2023/3/18.
//

#import <UIKit/UIKit.h>
#import "HorseRaceLampModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface HorseRaceLampItemView : UIView

//@property (nonatomic, copy) void (^reportClick)(void);

@property (nonatomic, copy) void (^boardItemClick)(NSInteger index);

- (instancetype)initWithFrame:(CGRect)frame model:(HorseRaceLampModel *)model;



@end

NS_ASSUME_NONNULL_END
