//
//  HorseRaceLampView.h
//  AFBrowser
//
//  Created by Apple on 2023/3/18.
//

#import <UIKit/UIKit.h>
#import "HorseRaceLampModel.h"

NS_ASSUME_NONNULL_BEGIN



@interface HorseRaceLampView : UIView

-(void)setItems:(NSArray <HorseRaceLampModel *>*)items;

-(void)stopAnimation;

-(void)startAnimation;

@property (nonatomic, copy) void (^linkBlock)(NSInteger index);



@end

NS_ASSUME_NONNULL_END
