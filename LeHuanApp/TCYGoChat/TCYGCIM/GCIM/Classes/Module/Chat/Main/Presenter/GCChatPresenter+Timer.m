//
//  GCChatPresenter+Timer.m
//  GCIM
//
//  Created by alfie on 2022/3/25.
//

#import "GCChatPresenter+Timer.h"
#import "GCChatPresenter+AirDrop.h"

@implementation GCChatPresenter (Timer)

- (AFTimer *)timer {
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:1 target:self selector:@selector(timerAction) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
    }
    return _timer;
}


#pragma mark - 定时器事件
- (void)timerAction {
    // 目前只有空投需要用到定时器，所以不用做条件判断
    // 后续有添加其他定时器事件，需要对定时器做统一的控制处理
    // 空投倒计时
    [self onAirDropTimerAction];
    
}



@end
