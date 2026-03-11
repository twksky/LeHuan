//
//  MWAlerterNormalView.h
//  MWAlerter
//
//  Created by apple on 2022/1/20.
//
//  通用弹窗

#import "MWAlerterView.h"

@interface MWAlerterNormalView : MWAlerterView

/** 代理 */
@property (nonatomic, weak) id <MWAlerterProtocol>  delegate;

/** X按钮 */
@property (nonatomic, strong) UIButton             *dismissBtn;
 
@end



