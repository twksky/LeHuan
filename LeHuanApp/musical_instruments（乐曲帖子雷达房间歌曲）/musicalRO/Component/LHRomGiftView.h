//
//  LHRomGiftView.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import <UIKit/UIKit.h>
#import "LeHuanApp-Swift.h"

NS_ASSUME_NONNULL_BEGIN

@interface LHRomGiftView : UIView

@property (strong, nonatomic) IBOutlet UIView *view;
@property (weak, nonatomic) IBOutlet LHUniBtn *btn;
@property (weak, nonatomic) IBOutlet UIImageView *icon;

-(void)Click:(int)type;
-(void)noClick:(int)type;

@end

@interface LHAnimationTool : NSObject

+(CABasicAnimation *)lh_AnimationKeyP:(NSString *)keyPath withBeginTime:(CFTimeInterval)beginTime withFromValue:(id)fromValue withToValue:(id)toValue withDuration:(CFTimeInterval)duration withRemovedOnCompletion:(BOOL)removedOnCompletion withFillMode:(NSString *)fillMode withTimingFunction:(CAMediaTimingFunction *)timingFunction withDelegate:(id<CAAnimationDelegate>)delegate;

@end

NS_ASSUME_NONNULL_END
