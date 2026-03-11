//
//  AFPageTableView.m
//  AFPageClient
//
//  Created by apple on 2021/3/5.
//

#import "AFPageTableView.h"

@implementation AFPageTableView

- (void)handlePan:(UIPanGestureRecognizer *)pan {
}


//让自身这个手势事件响应优先级低于其它手势事件
//只是在对于比它响应优先级低的手势调用
//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer  {
//    return NO;
//}

//让自身这个手势事件响应优先级高于其它手势事件
//只是在对于比它响应优先级高的手势调用
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRequireFailureOfGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return YES;
}

//// 共存  A手势或者B手势
//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
//    //return YES;
//    return NO;
//}

@end
