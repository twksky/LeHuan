//
//  GCGiftVapView.m
//  GCPublic
//
//  Created by xqh on 2022/2/23.
//

#import "GCGiftVapView.h"
#import <QGVAPlayer/QGVAPWrapView.h>
#import <QGVAPlayer/QGMP4HWDFileInfo.h>

#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/GCGiftModel.h>
#import <GCPublic/GCPublic.h>

#import "GoChat.h"
#import "QX9_GCGiftVapOperation_MY7.h"


static int vapMaxCount = 7;

@interface GCGiftVapView ()<VAPWrapViewDelegate,HWDMP4PlayDelegate>

@property (nonatomic, strong) QGVAPWrapView *wrapView ;
@property (nonatomic, strong) VAPView * mp4View;
@property (nonatomic, strong) NSMutableArray <QX9_GCGiftVapModel_MY7 *>*vapModelArray;

@property (nonatomic, copy) void(^completeBlock)(BOOL success);


/** 串行队列 */
@property (nonatomic, strong) dispatch_queue_t     queue;

/** 信号量控制 */
@property (nonatomic, strong) dispatch_semaphore_t semaphore;


@property (nonatomic, strong) NSOperationQueue *operationQueue;

@end

@implementation GCGiftVapView
static void *GCGiftDisplayServiceQueueKey = &GCGiftDisplayServiceQueueKey;


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.queue = dispatch_queue_create("com.gochat.gift.display", DISPATCH_QUEUE_SERIAL);
        dispatch_queue_set_specific(self.queue, GCGiftDisplayServiceQueueKey, &GCGiftDisplayServiceQueueKey, NULL);
        self.semaphore = dispatch_semaphore_create(1);
        
        self.operationQueue = [[NSOperationQueue alloc] init];
        self.operationQueue.maxConcurrentOperationCount = 1;
    }
    return self;
}


- (void)addGiftModel:(GCGiftModel *)gift priority:(GCGiftDisplayPriority)priority {
    GCGiftModel *realGift = gift.type == GCGiftTypeBindBox ? gift.realGift : gift;
    
    if (realGift.format == GCGiftFormatTypeMp4) {
        GCLog(@"[Vap ---加入前，当前队列数：%ld-- %ld",self.vapModelArray.count,priority);
        
        QX9_GCGiftVapModel_MY7 *vapModel = [QX9_GCGiftVapModel_MY7 modelWithGift:realGift priority:priority timestamp:ServerTimestamp];
        [self addVapModelToArray:vapModel];
        GCLog(@"[Vap ---加入后，当前队列数：%ld-- ",self.vapModelArray.count);

        [self addOperationWithModel:vapModel];
    }
}

- (void)addAirDrop {
    QX9_GCGiftVapModel_MY7 *vapModel = [QX9_GCGiftVapModel_MY7 modelWithGift:nil priority:GCGiftDisplayPriorityAirdrop timestamp:ServerTimestamp];
    vapModel.playType = GCVapPlayType_Airdrop;
    [self addVapModelToArray:vapModel];
    
    GCLog(@"[Vap ---加入空投后，当前队列数：%ld-- ",self.vapModelArray.count);
    [self addOperationWithModel:vapModel];
}

- (void)addMatchMarkingAnimation:(NSString *)url {
    QX9_GCGiftVapModel_MY7 *vapModel = [QX9_GCGiftVapModel_MY7 modelWithGift:nil priority:GCGiftDisplayPriorityAirdrop timestamp:ServerTimestamp];
    vapModel.animationUrl = url;
    vapModel.playType = GCVapPlayType_MatchMarking;
    [self addVapModelToArray:vapModel];
    
    GCLog(@"[Vap ---加入相亲动画，当前队列数：%ld-- ",self.vapModelArray.count);
    [self addOperationWithModel:vapModel];
}


- (void)addVapModelToArray:(QX9_GCGiftVapModel_MY7 *)vapModel {
    if (self.vapModelArray.count >= vapMaxCount) {
        if (vapModel.priority == GCGiftDisplayPriorityLow) {///低优先级没资格进满员队列
            return;
        }
        NSSortDescriptor *sort = [NSSortDescriptor sortDescriptorWithKey:@"priority" ascending:NO];
        NSSortDescriptor *sort2 = [NSSortDescriptor sortDescriptorWithKey:@"timestamp" ascending:NO];
        NSMutableArray *sortArray = [[self.vapModelArray sortedArrayUsingDescriptors:@[sort,sort2]] mutableCopy];
        
        __block QX9_GCGiftVapModel_MY7 *willOutModel;
        ///高优先级替换 最 低优先级
        [sortArray enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(QX9_GCGiftVapModel_MY7 *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.priority < vapModel.priority) {
                *stop = YES;
                willOutModel = obj;
            }
        }];
        if (willOutModel) {///有需要替换的
            __block NSInteger priorityIdx = self.vapModelArray.count; ///新model要插入的位置
            [self.vapModelArray enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(QX9_GCGiftVapModel_MY7 *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if (willOutModel.timestamp == obj.timestamp) {
                    [self.vapModelArray removeObjectAtIndex:idx];
                }
                if (vapModel.priority > obj.priority) {
                    priorityIdx = idx;
                }
            }];
            [self.vapModelArray insertObject:vapModel atIndex:priorityIdx];
        }
        
    } else {
        if (vapModel.playType == GCVapPlayType_Airdrop ||
            vapModel.playType == GCVapPlayType_MatchMarking) {
            [self.vapModelArray insertObject:vapModel atIndex:0];
        } else {
            [self.vapModelArray addObject:vapModel];
        }
    }
}

- (void)addOperationWithModel:(QX9_GCGiftVapModel_MY7 *)vapModel {
    
    if (self.operationQueue.operationCount > 0) {
        GCLog(@"[vap  ---- self.operationQueue.operationCount");
        return;
    }

    [self.vapModelArray removeObject:vapModel];
    GCLog(@"[Vap ---剩余队列数：%ld-- ",self.vapModelArray.count);

    __weak typeof(self) weakSelf = self;

    QX9_GCGiftVapOperation_MY7 *op = [QX9_GCGiftVapOperation_MY7 addOperationWithGCGiftVapModel:vapModel complete:^(QX9_GCGiftVapModel_MY7 *vapModel) {
        GCLog(@"[Vap ---enter-- %@",vapModel.gift.dynamicSrc);
        __weak typeof(vapModel) weakvapModel = vapModel;
        [weakSelf showAnimationVapModel:vapModel completeBlock:^(BOOL success) {
            GCLog(@"[Vap ---leave-- %@",vapModel.gift.dynamicSrc);
            weakvapModel.playStatus = GCGiftDisplayPlayStatus_Finish;
        }];
    }];
    op.completionBlock = ^{
        GCLog(@"op complete  gift count = %ld",weakSelf.vapModelArray.count);
        if (weakSelf.vapModelArray.count > 0) {
            [weakSelf addOperationWithModel:weakSelf.vapModelArray[0]];
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
            
             if (weakSelf.viewLevel == 0) [weakSelf.superview sendSubviewToBack:weakSelf];
            });
        }
    };

    [self.operationQueue addOperation:op];
    GCLog(@"self.operationQueue.operationCount = %ld",self.operationQueue.operationCount);

}


- (void)showAnimationVapModel:(QX9_GCGiftVapModel_MY7 *)vapModel completeBlock:(void (^)(BOOL success))completeBlock {
    self.completeBlock = completeBlock;
//    _currentVapModel = vapModel;
    
    //QGVAPWrapView方式
    //如果要让小礼物显示在下半部分 直接用这个frame值  且使用QGVAPWrapViewContentModeScaleToFill
//    CGRect frame = vapModel.big?self.bounds:CGRectMake(0, self.frame.size.height/2,self.frame.size.width, self.frame.size.height/2);
    //半屏效果是否只是视觉上的差别？
//    wrapView.center = self.center;
//    dispatch_async(dispatch_get_main_queue(), ^{
//        self.hidden = NO;
    
    switch (vapModel.playType) {
        case GCVapPlayType_Gift: {
            if (vapModel.gift) {
                __weak typeof(self) weakSelf = self;

                MWLog(@"-------------------------- 开始下载礼物 --------------------------");
                [GoChat.downloadService loadingGift:vapModel.gift.dynamicSrc completion:^(NSString *path, NSError *error) {
                    MWLog(@"-------------------------- 礼物下载结束:%@ --------------------------", error ?: path);
                    if(![weakSelf resourceCanPlay:path]){
                        if (weakSelf.completeBlock) weakSelf.completeBlock(NO);
                        return;
                    }
                    GCLog(@"[vap  play path = %@",path);
                    [weakSelf.wrapView playHWDMP4:path repeatCount:0 delegate:weakSelf];
                }];
            } else {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (self.completeBlock) self.completeBlock(NO);
                });
            }
        }
            break;
            
        case GCVapPlayType_Airdrop: {
            NSBundle *giftBundle = [GCGiftModuleService assetsBundle];
            //文件路径
            NSString *path = [giftBundle pathForResource:@"gift_vap_airdrop.mp4" ofType:nil];
            MWSafePerformOnMainThead(^{
                [self.wrapView playHWDMP4:path repeatCount:0 delegate:self];
            });
        }
            break;
            
        case GCVapPlayType_MatchMarking:{
            if (vapModel.animationUrl.length) {
                __weak typeof(self) weakSelf = self;

//                MWLog(@"-------------------------- 开始下载礼物 --------------------------");
                [GoChat.downloadService loadingGift:vapModel.animationUrl completion:^(NSString *path, NSError *error) {
//                    MWLog(@"-------------------------- 礼物下载结束:%@ --------------------------", error ?: path);
                    if(![weakSelf resourceCanPlay:path]){
                        if (weakSelf.completeBlock) weakSelf.completeBlock(NO);
                        return;
                    }
                    GCLog(@"[vap  play path = %@",path);
                    [weakSelf.wrapView playHWDMP4:path repeatCount:0 delegate:weakSelf];
                }];
            } else {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (self.completeBlock) self.completeBlock(NO);
                });
            }
        }
            break;
        default:
            dispatch_async(dispatch_get_main_queue(), ^{
                if (self.completeBlock) self.completeBlock(NO);
            });
            break;
    }
}

//本地验证能否播放
- (BOOL)resourceCanPlay:(NSString *)resPath {
    NSFileManager *fileMgr = [NSFileManager defaultManager];
    if (![fileMgr fileExistsAtPath:resPath] || ![resPath hasSuffix:@".mp4"]) {
        GCLog(@"礼物有问题：文件是否存在%@------文件路径:%@",[fileMgr fileExistsAtPath:resPath] ? @"是": @"否",resPath);
        //如果本地不存在该礼物，直接return, 因为礼物文件不存在的话，QGVAPWrapView不会走任何回调
        return NO;
    }
    if ([MWCache.parsedGiftPath containsObject:resPath]) {
        return YES;
    }
    //如果播放一个非vap的视频 会崩溃， 这里拦截一下
    //解析是否很耗资源？   --- 加缓存
    QGMP4HWDFileInfo *fileInfo = [[QGMP4HWDFileInfo alloc] init];
    fileInfo.filePath = resPath;
    fileInfo.mp4Parser = [[QGMP4ParserProxy alloc] initWithFilePath:fileInfo.filePath];
    [fileInfo.mp4Parser parse];
    QGMP4Box *vapc = [fileInfo.mp4Parser.rootBox subBoxOfType:QGMP4BoxType_vapc];
    if (!vapc) {
        GCLog(@"礼物格式有问题");
        return NO;
    }
    [MWCache.parsedGiftPath addObject:resPath];
    return YES;
}

//vapWrap_viewDidStartPlayMP4 ->  vapWrap_viewDidFinishPlayMP4 ->  vapWrap_viewDidStopPlayMP4

#pragma mark -  VAPWrapViewDelegate delegate
- (BOOL)vapWrap_viewshouldStartPlayMP4:(VAPView *)container config:(QGVAPConfigModel *)config{
    return YES;
}

- (void)vapWrap_viewDidStartPlayMP4:(VAPView *)container{
    if (self.operationQueue.operationCount > 0) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.viewLevel > 0) {
                return;
            }
            [[UIApplication sharedApplication].keyWindow endEditing:YES];
            NSInteger insertIdx = -1;
            NSInteger nowIdx = insertIdx;
            for (NSInteger i = self.superview.subviews.count -1; i >= 0 ; i --) {
                UIView *subV = self.superview.subviews[i];
                if (subV.tag > GCChatViewLevel_VapView && (subV.tag > 10000 && subV.tag < 900300)) {
                    insertIdx = MAX(0, i-1);
                }
                if ([subV isEqual:self]) {
                    nowIdx = i;
                }
            }
//            GCLog(@"self.superview subviews :%@ ----- nowidx :%ld  ----- insertIdx :%ld",self.superview.subviews,nowIdx,insertIdx);
            if (insertIdx == -1 || nowIdx == -1) {
                [self.superview bringSubviewToFront:self];
            } else {
                [self.superview exchangeSubviewAtIndex:nowIdx withSubviewAtIndex:insertIdx];
            }
        });
    }

    GCLog(@"[VapTag- vapWrap_viewDidStartPlayMP4 %@",container.hwd_MP4FilePath);
}
- (void)vapWrap_viewDidPlayMP4AtFrame:(QGMP4AnimatedImageFrame*)frame view:(VAPView *)container{
//   NSLog(@"[VapTag- vapWrap_viewDidPlayMP4AtFrame");
}
- (void)vapWrap_viewDidStopPlayMP4:(NSInteger)lastFrameIndex view:(VAPView *)container{
    GCLog(@"[VapTag- vapWrap_viewDidStopPlayMP4");

    if (self.completeBlock) {
        self.completeBlock(YES);
        self.completeBlock = nil;
    }
}
- (void)vapWrap_viewDidFinishPlayMP4:(NSInteger)totalFrameCount view:(VAPView *)container{
    //单次礼物结束会走这里
    GCLog(@"[VapTag- vapWrap_viewDidFinishPlayMP4");
//    if (self.completeBlock) {
//        self.completeBlock(YES);
//        self.completeBlock = nil;
//    }
}
- (void)vapWrap_viewDidFailPlayMP4:(NSError *)error{
    GCLog(@"[VapTag- vapWrap_viewDidFailPlayMP4%@",error);

    if (self.completeBlock) {
        self.completeBlock(NO);
        self.completeBlock = nil;
    }

}

// 播放带声音的文件必须实现的方法
- (NSString *)vapWrapview_contentForVapTag:(NSString *)tag resource:(QGVAPSourceInfo *)info{
    return tag;
}

- (void)vapWrapView_loadVapImageWithURL:(NSString *)urlStr context:(NSDictionary *)context completion:(VAPImageCompletionBlock)completionBlock{
    dispatch_async(dispatch_get_main_queue(), ^{
        completionBlock(nil,nil,urlStr);
    });
}



#pragma mark -  mp4 hwd delegate

#pragma mark -- 播放流程
//- (void)viewDidStartPlayMP4:(VAPView *)container {
////    TKLog(@"VapTag- viewDidStartPlayMP4");
//}
//
//- (void)viewDidFinishPlayMP4:(NSInteger)totalFrameCount view:(UIView *)container {
//    //note:在子线程被调用
//    //单次礼物结束会走这里
////    TKLog(@"VapTag- viewDidFinishPlayMP4");
//}
//
//- (void)viewDidPlayMP4AtFrame:(QGMP4AnimatedImageFrame *)frame view:(UIView *)container {
//    //note:在子线程被调用
//}
//
//- (void)viewDidStopPlayMP4:(NSInteger)lastFrameIndex view:(UIView *)container {
//    //note:在子线程被调用
////    TKLog(@"VapTag- viewDidStopPlayMP4");
////    __weak typeof (self) weakSelf = self;
////    dispatch_async(dispatch_get_main_queue(), ^{
////        [container removeFromSuperview];
////        if (weakSelf.showViewFinishBlock) {
////            weakSelf.showViewFinishBlock(YES,weakSelf.currentVapModel);
////        }
////    });
//}
//
//- (BOOL)shouldStartPlayMP4:(VAPView *)container config:(QGVAPConfigModel *)config {
//    return YES;
//}
//
//- (void)viewDidFailPlayMP4:(NSError *)error {
////    TKLog(@"VapTag- viewDidFailPlayMP4");
////    __weak typeof (self) weakSelf = self;
////    dispatch_async(dispatch_get_main_queue(), ^{
////        if (weakSelf.showViewFinishBlock) {
////            weakSelf.showViewFinishBlock(YES,weakSelf.currentVapModel);
////        }
////    });
//}


#pragma mark - lazy



- (VAPView *)mp4View {
    if (!_mp4View) {
        _mp4View = [[VAPView alloc] initWithFrame:self.bounds];
        [self addSubview:_mp4View];
    }
    return _mp4View;
}

- (QGVAPWrapView *)wrapView {
    if (!_wrapView) {
        _wrapView = [[QGVAPWrapView alloc] initWithFrame:self.bounds];
        _wrapView.contentMode = QGVAPWrapViewContentModeAspectFill;
        _wrapView.autoDestoryAfterFinish = YES;
        _wrapView.backgroundColor = [UIColor clearColor];
        _wrapView.userInteractionEnabled = NO;
        [self addSubview:_wrapView];
    }
    return _wrapView;
}

- (NSMutableArray *)vapModelArray {
    if (!_vapModelArray) {
        _vapModelArray = [[NSMutableArray alloc] initWithCapacity:vapMaxCount];
    }
    return _vapModelArray;
}




@end



#pragma mark -
#pragma mark - GCGiftVapModel

@implementation QX9_GCGiftVapModel_MY7

+ (instancetype)modelWithGift:(GCGiftModel *)gift priority:(GCGiftDisplayPriority)priority timestamp:(int64_t)timestamp {
    QX9_GCGiftVapModel_MY7 *vapModel = [QX9_GCGiftVapModel_MY7 new];
    vapModel.gift = gift;
    if (gift) {
        vapModel.playType = GCVapPlayType_Gift;
    }
    vapModel.priority = priority;
    vapModel.timestamp = timestamp;
    return vapModel;
}
@end



