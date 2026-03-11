//
//  GCShitiGiftReceiveTostViewQueueManager.m
//  GCGift
//
//  Created by twksky on 2025/11/10.
//

#import "GCShitiGiftReceiveTostViewQueueManager.h"
#import "GCShitiGiftReceiveTostView.h"

NSDictionary<NSString *,NSMutableArray<GCGiftModel *> *> *Glob_ShititostDic;

@interface GCShitiGiftReceiveTostViewQueueItem : NSObject

@property (nonatomic, strong) GCShitiGiftReceiveTostView *toastView;
@property (nonatomic, weak) UIView *superView;

@end

@implementation GCShitiGiftReceiveTostViewQueueItem

@end

@interface GCShitiGiftReceiveTostViewQueueManager ()

/// 队列
@property (nonatomic, strong) NSMutableArray<GCShitiGiftReceiveTostViewQueueItem *> *queue;

/// 当前正在显示的视图
@property (nonatomic, weak) GCShitiGiftReceiveTostView *currentView;

@end

@implementation GCShitiGiftReceiveTostViewQueueManager

+ (instancetype)sharedManager {
    static GCShitiGiftReceiveTostViewQueueManager *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[GCShitiGiftReceiveTostViewQueueManager alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _queue = [NSMutableArray array];
    }
    return self;
}

- (void)enqueueAndShowToastView:(GCShitiGiftReceiveTostView *)toastView inView:(UIView *)superView {
    if (!toastView || !superView) {
        return;
    }
    
    // 创建队列项
    GCShitiGiftReceiveTostViewQueueItem *item = [[GCShitiGiftReceiveTostViewQueueItem alloc] init];
    item.toastView = toastView;
    item.superView = superView;
    
    // 如果当前没有显示的视图，直接显示
    if (!self.currentView || self.currentView.superview == nil) {
        self.currentView = toastView;
        [toastView showInView:superView];
    } else {
        // 否则加入队列等待
        [self.queue addObject:item];
    }
}

- (void)notifyCurrentViewDismissed {
    // 清空当前视图引用
    [self.currentView removeFromSuperview];
    self.currentView = nil;
    
    // 如果队列中有待显示的视图，显示下一个
    while (self.queue.count > 0) {
        GCShitiGiftReceiveTostViewQueueItem *nextItem = self.queue.firstObject;
        [self.queue removeObjectAtIndex:0];
        
        // 检查父视图是否还存在
        if (nextItem.superView && nextItem.toastView) {
            self.currentView = nextItem.toastView;
            [nextItem.toastView showInView:nextItem.superView];
            break; // 成功显示后退出循环
        }
        // 如果父视图已释放，继续处理下一个（循环继续）
    }
}

- (void)clearQueue {
    [self.currentView removeFromSuperview];
    [self.queue removeAllObjects];
    self.currentView = nil;
}

@end

