//
//  MWAlerterSheetNormalView.h
//  MWAlerter
//
//  Created by apple on 2022/4/21.
//
//  底部通用弹窗容器

#import "MWAlerterView.h"
#import "MWAlerter.h"
#import "MWAlerterStyle.h"
#import "MWAlerterProtocol.h"

@interface MWAlerterSheetNormalView : MWAlerterView

/** 代理 */
@property (nonatomic, weak) id <MWAlerterProtocol>  delegate;

@end



