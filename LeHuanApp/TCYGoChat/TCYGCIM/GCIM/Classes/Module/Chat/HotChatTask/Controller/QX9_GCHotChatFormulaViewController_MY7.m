//
//  GCHotChatFormulaViewController.m
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//

#import "QX9_GCHotChatFormulaViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCHotChatGiftView_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <AudioToolbox/AudioToolbox.h>
#import "QX9_GCStrokeLabel_MY7.h"
#import "QX9_GCHotChatGiftAlertView_MY7.h"
#import "MOAnimationView.h"
#import "QX9_GCHotChatBallProgressView_MY7.h"
#import "QX9_GCHotChatCompondModel_MY7.h"
#import "TCYGCCommonDatabase.h"
#import "TCYGCApi+IM.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCHotChatFormulaViewController_MY7 ()
//罗盘底图
@property (nonatomic, strong) UIImageView *compassView;
//合成成功，罗盘变化动画
@property (nonatomic, strong) MOAnimationView *compassAnimationView;
//罗盘动画是否已经加载到内存
@property (nonatomic, assign) BOOL isLoadedCompassAnimationFile;
//中间合成布局
@property (nonatomic, strong) UIView *centerView;
//获得能量描述
@property (nonatomic, strong) QX9_GCStrokeLabel_MY7 *centerLabel;
//唤醒文字图片
@property (nonatomic, strong) UIImageView *wakeupTextIcon;
//水晶球进度
@property (nonatomic, strong) QX9_GCHotChatBallProgressView_MY7 *progressView;
//合成礼物集合
@property (nonatomic, strong) NSMutableArray<QX9_GCHotChatGiftView_MY7 *> *giftViews;
//合成礼物model集合
@property (nonatomic, strong) NSMutableArray<QX9_GCHotChatGiftViewModel_MY7 *> *giftViewModels;

@end

@implementation QX9_GCHotChatFormulaViewController_MY7

- (void)dealloc {
    GCLog(@"dealloc success");
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// view初始化和布局
- (void)setupViews {
    self.view.backgroundColor = UIColor.clearColor;
    [self.view addSubview:self.compassAnimationView];
    [self.compassAnimationView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(GCScaleFloat(32));
        make.size.mas_equalTo(CGSizeMake(GCScaleFloat(300), GCScaleFloat(300)));
        make.centerX.mas_equalTo(0);
    }];
    [self.view addSubview:self.compassView];
    [self.compassView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(GCScaleFloat(32));
        make.size.mas_equalTo(CGSizeMake(GCScaleFloat(300), GCScaleFloat(300)));
        make.centerX.mas_equalTo(0);
    }];
    [self.compassView addSubview:self.centerView];
    [self.centerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(GCScaleFloat(106));
        make.centerX.mas_equalTo(0);
        make.size.mas_equalTo(CGSizeMake(GCScaleFloat(80), GCScaleFloat(100)));
    }];
    [self.centerView addSubview:self.progressView];
    [self.progressView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.mas_equalTo(0);
        make.height.equalTo(self.progressView.mas_width);
    }];
    [self.progressView addSubview:self.wakeupTextIcon];
    [self.wakeupTextIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(32, 20));
        make.centerX.mas_equalTo(0);
        make.centerY.mas_equalTo(0);
    }];
    [self.centerView addSubview:self.centerLabel];
    [self.centerLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.mas_equalTo(0);
        make.bottom.mas_equalTo(0);
    }];
}

/// 数据初始化和绑定
- (void)bindData {
    [self.giftViewModels enumerateObjectsUsingBlock:^(QX9_GCHotChatGiftViewModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCHotChatGiftView_MY7 *giftView = [[QX9_GCHotChatGiftView_MY7 alloc] init];
        [self.giftViews addObject:giftView];
        [self.compassView addSubview:giftView];
        [giftView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(GCScaleFloat(88), GCScaleFloat(88)));
            switch (idx) {
                case 0:
                    make.top.mas_equalTo(GCScaleFloat(-31));
                    make.centerX.mas_equalTo(0);
                    break;
                case 1:
                    make.top.mas_equalTo(GCScaleFloat(36));
                    make.right.mas_equalTo(GCScaleFloat(12));
                    break;
                case 2:
                    make.top.mas_equalTo(GCScaleFloat(172));
                    make.right.mas_equalTo(GCScaleFloat(12));
                    break;
                case 3:
                    make.bottom.mas_equalTo(GCScaleFloat(31));
                    make.centerX.mas_equalTo(0);
                    break;
                case 4:
                    make.top.mas_equalTo(GCScaleFloat(172));
                    make.left.mas_equalTo(GCScaleFloat(-13));
                    break;
                case 5:
                    make.top.mas_equalTo(GCScaleFloat(36));
                    make.left.mas_equalTo(GCScaleFloat(-13));
                    break;
                default:
                    break;
            }
        }];
        giftView.viewModel = obj;
    }];
    [self getAddedGifts];
    self.centerLabel.text = [NSString stringWithFormat:@"唤醒完成后可获取\n%lld能量值", self.model.energy/100];
    QX9_GCHotChatGiftViewModel_MY7 *freeGiftModel = self.giftViewModels.firstObject;
    if (self.needShowGetGiftAnimation) {
        freeGiftModel.isActivated = NO;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self doGetFreeGfitAnimation];
        });
    } else {
        freeGiftModel.isActivated = YES;
    }
}

/// 获取已经添加的礼物
- (void)getAddedGifts {
    @weakify(self);
    [[[[self.api makeDataClass:GCHotChatAddedGiftsModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCHotChatAddedGiftsModel *model = (GCHotChatAddedGiftsModel *)response.data;
        [self.giftViewModels enumerateObjectsUsingBlock:^(QX9_GCHotChatGiftViewModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            for (GCHotChatAddGiftModel *tmp in model.gift) {
                if (tmp.rank == obj.rank) {
                    obj.isActivated = YES;
                    if (tmp.giftId == obj.giftId) {
                        //无需更新数据
                        return;
                    }
                    //更新为已添加数据
                    GCGiftModel *gift = [GCCommonDatabase getGiftWithGid:tmp.giftId];
                    obj.giftIconUrl = [gift.staticSrc gc_imageUrlWithQuality:20];
                    obj.coinNumStr = @(gift.coin/100).stringValue;
                    obj.giftId = gift.gId;
                }
            }
        }];
        [self checkActivateState];
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.show(response.msg);
    }] getHotChatAlreadyAddedGiftWithSeriesId:self.model.seriesId];
}

/// 检验礼物添加状态
- (void)checkActivateState {
    __block BOOL allActivated = YES;
    __block BOOL hasActivatedOne = NO;
    __block NSInteger completedCount = 0;
    [self.giftViewModels enumerateObjectsUsingBlock:^(QX9_GCHotChatGiftViewModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.isActivated) {
            if (idx != 0) {
                hasActivatedOne = YES;
            }
            completedCount += 1;
        } else {
            allActivated = NO;
        }
    }];
    if (allActivated) {
        self.wakeupTextIcon.alpha = 1.0;
        self.centerLabel.alpha = 1.0;
        self.progressView.userInteractionEnabled = YES;
        self.compassView.image = nil;
        [self setAnimationWithName:@"im_hotchat_compass" animationView:self.compassAnimationView];
        @weakify(self);
        [self.compassAnimationView playWithPlayTimes:0 completeBlock:^(BOOL complete) {
           
        }];
        self.compassAnimationView.alpha = 0.0;
        [UIView animateWithDuration:0.3 animations:^{
            self.compassAnimationView.alpha = 1.0;
        }];
    } else {
        self.wakeupTextIcon.alpha = 0.3;
        self.centerLabel.alpha = 0.2;
        self.progressView.userInteractionEnabled = NO;
        self.compassAnimationView.alpha = 0.0;
        self.compassView.image = [GCIMModuleService imageNamed:@"hotchat_compass"];;
    }
    !self.hasAddedGiftHandler ?: self.hasAddedGiftHandler(hasActivatedOne, self);
    self.progressView.level = completedCount;
}

/// 设置json动画
- (void)setAnimationWithName:(NSString *)name animationView:(MOAnimationView *)animationView {
    if ([name isEqualToString:@"im_hotchat_compass"]) {
        if (self.isLoadedCompassAnimationFile) {
            return;
        }
        self.isLoadedCompassAnimationFile = YES;
    }
    NSBundle *bundle = [NSBundle bundleForClass:[self class]];
    NSURL *url = [bundle URLForResource:@"GCIM" withExtension:@"bundle"];
    bundle = [NSBundle bundleWithURL:url];
    [animationView makeAnimationWithName:name subdirectory:@"Json" bundle:bundle];
}

/// 唤醒事件
- (void)wakeupAction {
    @weakify(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWCache.hotChatCompoundHistorySeriesId = self.model.seriesId;
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidCompoundEnergy object:nil];
        [self returnAllGiftToPack];
        QX9_GCHotChatGiftViewModel_MY7 *viewModel = self.giftViewModels.firstObject;
        viewModel.isActivated = NO;
        self.progressView.level = GCHotChatBallProgressLevelNone;
        self.compassView.alpha = 0.5;
        self.compassAnimationView.alpha = 1.0;
        [UIView animateWithDuration:0.3 animations:^{
            self.compassAnimationView.alpha = 0.f;
            self.compassView.alpha = 1;
        }];
        self.compassView.userInteractionEnabled = NO;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self doGetFreeGfitAnimation];
            self.compassView.userInteractionEnabled = YES;
        });
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.show(response.msg);
        if (response.code == GCResponseCodeFailed_Refresh) {
            //刷新数据
            !self.wakeupFailHandler ?: self.wakeupFailHandler(self.model.seriesId);
        }
    }] reqHotChatCompoundWithSeriesId:self.model.seriesId];
}

/// 添加礼物网络请求
/// @param giftModel 礼物model
- (void)addGiftWithGiftModel:(QX9_GCHotChatGiftViewModel_MY7 *)giftModel {
    GCHotChatAddGiftModel *reqModel = [[GCHotChatAddGiftModel alloc] init];
    reqModel.seriesId = self.model.seriesId;
    reqModel.giftId = giftModel.giftId;
    reqModel.rank = giftModel.rank;
    @weakify(self);
    [[[[self.api makeDataClass:GCHotChatCompondSuccessModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        giftModel.isActivated = YES;
        [self checkActivateState];
        GCHotChatCompondSuccessModel *model = (GCHotChatCompondSuccessModel *)response.data;
        !self.coinChangeHandler ?: self.coinChangeHandler(model.coin);
        NSDictionary *trackAttr = @{
            @"item_price": @(giftModel.coinNumStr.intValue),
            @"rank": @(giftModel.rank),
            @"is_bag": [NSNumber numberWithBool:model.fromBag],
        };
    }] makeFailureHandler:^(MWResponseModel *response) {
        // 重置回原状态
        if (response.code == GCResponseCodeFailedLackCoin ||
            response.code == GCResponseCodeFailedLackCoinTotal) {
            [MWAlerter alertBalanceNotEnoughWithFrontPage:@"金币购买礼物" isFake:response.code == GCResponseCodeFailedLackCoinTotal];
        } else {
            MWToast.show(response.msg);
        }
        
    }] addGiftForHotChatComoundWithParam:[reqModel yy_modelToJSONObject]];
}

#pragma mark - Public

/// 将所有礼物回退到背包
- (void)returnAllGiftToPack {
    [self.giftViewModels enumerateObjectsUsingBlock:^(QX9_GCHotChatGiftViewModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        obj.isActivated = idx == 0;
        NSNumber *giftId = self.model.giftIds[idx];
        if (giftId.longLongValue != obj.giftId) {
            GCGiftModel *gift = [GCCommonDatabase getGiftWithGid:giftId.longLongValue];
            obj.giftIconUrl = [gift.staticSrc gc_imageUrlWithQuality:20];
            obj.coinNumStr = @(gift.coin/100).stringValue;
            obj.giftId = giftId.longLongValue;
        }
    }];
    self.compassAnimationView.alpha = 0.0;
    [self.compassAnimationView stop];
    self.compassView.image = [GCIMModuleService imageNamed:@"hotchat_compass"];;
    [self checkActivateState];
    !self.hasAddedGiftHandler ?: self.hasAddedGiftHandler(NO, self);
}

/// 执行获得免费礼物动画
- (void)doGetFreeGfitAnimation {
    GCGiftModel *gift = [GCCommonDatabase getGiftWithGid:self.giftViewModels.firstObject.giftId];
    QX9_GCHotChatGiftAlertView_MY7 *alertView = QX9_GCHotChatGiftAlertView_MY7.new.giftIconUrl(gift.staticSrc).giftName(gift.name);
    alertView.frame = self.view.bounds;
    QX9_GCHotChatGiftView_MY7 *view = self.giftViews.firstObject;
    CGRect targetFrame = [view convertRect:view.giftView.frame toView:self.view];
    @weakify(self);
    [alertView showFromSuperView:self.view giftIconTargetFrame:targetFrame cmpletion:^{
        @strongify(self);
        QX9_GCHotChatGiftViewModel_MY7 *viewModel = self.giftViewModels.firstObject;
        viewModel.isActivated = YES;
        AudioServicesPlaySystemSound(1520);
        [self checkActivateState];
    }];
}

/// 重新播放动画
- (void)reStartAnimationIfNeed {
    [self.progressView forcePlay];
    if (self.compassAnimationView.alpha == 1) {
        [self setAnimationWithName:@"im_hotchat_compass" animationView:self.compassAnimationView];
        [self.compassAnimationView playWithPlayTimes:0 completeBlock:nil];
    }
    QX9_GCHotChatGiftViewModel_MY7 *firstModel = self.giftViewModels.firstObject;
    if (firstModel.isActivated && !firstModel.firstAnimationComplete) {
        firstModel.isActivated = NO;
        firstModel.isActivated = YES;
    }
}

/// 是否能够返回背包礼物
- (BOOL)ifCanReturnGiftToPack {
    __block BOOL hasActivatedOne = NO;
    [self.giftViewModels enumerateObjectsUsingBlock:^(QX9_GCHotChatGiftViewModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (idx != 0 && obj.isActivated) {
            hasActivatedOne = YES;
            *stop = YES;
        }
    }];
    return hasActivatedOne;
}

/// 将免费礼物状态设为未激活，避免执行动画前就亮起
- (void)resetFirstGiftState {
    if (self.giftViewModels.count == 0) {
        return;
    }
    QX9_GCHotChatGiftViewModel_MY7 *model = self.giftViewModels.firstObject;
    model.isActivated = NO;
}

#pragma mark - Setter

- (void)setModel:(QX9_GCHotChatCompondModel_MY7 *)model {
    _model = model;
    [model.giftIds enumerateObjectsUsingBlock:^(NSNumber * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        GCGiftModel *gift = [GCCommonDatabase getGiftWithGid:obj.integerValue];
        QX9_GCHotChatGiftViewModel_MY7 *giftModel = [[QX9_GCHotChatGiftViewModel_MY7 alloc] init];
        giftModel.giftIconUrl = [gift.staticSrc gc_imageUrlWithQuality:20];
        giftModel.giftId = obj.integerValue;
        giftModel.coinNumStr = @(gift.coin/100).stringValue;
        giftModel.rank = idx + 1;
        @weakify(self);
        giftModel.didClickHandler = ^(QX9_GCHotChatGiftViewModel_MY7 * _Nonnull model) {
            @strongify(self);
            if (model.isActivated) {
                return;
            }
            AudioServicesPlaySystemSound(1520);
            [self addGiftWithGiftModel:model];
        };
        [self.giftViewModels addObject:giftModel];
    }];
}

#pragma mark - Getter

- (UIImageView *)compassView {
    if (!_compassView) {
        _compassView = [[UIImageView alloc] init];
        _compassView.image = [GCIMModuleService imageNamed:@"hotchat_compass"];
        _compassView.contentMode = UIViewContentModeScaleAspectFill;
        _compassView.userInteractionEnabled = YES;
    }
    return _compassView;
}

- (UIView *)centerView {
    if (!_centerView) {
        _centerView = [[UIView alloc] init];
    }
    return _centerView;
}

- (NSMutableArray<QX9_GCHotChatGiftView_MY7 *> *)giftViews {
    if (!_giftViews) {
        _giftViews = [NSMutableArray array];
    }
    return _giftViews;
}

- (NSMutableArray<QX9_GCHotChatGiftViewModel_MY7 *> *)giftViewModels {
    if (!_giftViewModels) {
        _giftViewModels = [NSMutableArray array];
    }
    return _giftViewModels;
}

- (QX9_GCStrokeLabel_MY7 *)centerLabel {
    if (!_centerLabel) {
        _centerLabel = [[QX9_GCStrokeLabel_MY7 alloc] init];
        _centerLabel.font = GCFont_Regular(10);
        _centerLabel.textColor = UIColor.whiteColor;
        _centerLabel.strokeColor = [UIColor colorWithHexString:@"#A170FF" alpha:0.73];
        _centerLabel.strokeWidth = 3;
        _centerLabel.numberOfLines = 0;
        _centerLabel.layer.shadowRadius = 6;
        _centerLabel.layer.shadowColor = [UIColor colorWithHexString:@"#A170FF" alpha:1.0].CGColor;
        _centerLabel.layer.shadowOffset = CGSizeMake(0, 0);
        _centerLabel.layer.shadowOpacity = 1.0;
        _centerLabel.textAlignment = NSTextAlignmentCenter;
        _centerLabel.text = @"唤醒完成后可获取\n360能量值";
        _centerLabel.alpha = 0.2;
    }
    return _centerLabel;
}

- (UIImageView *)wakeupTextIcon {
    if (!_wakeupTextIcon) {
        _wakeupTextIcon = [[UIImageView alloc] init];
        _wakeupTextIcon.image = [GCIMModuleService imageNamed:@"hotchat_wakeup_text"];
        _wakeupTextIcon.alpha = 0.3;
    }
    return _wakeupTextIcon;
}

- (MOAnimationView *)compassAnimationView {
    if (!_compassAnimationView) {
        _compassAnimationView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
        _compassAnimationView.alpha = 0;
    }
    return _compassAnimationView;
}

- (QX9_GCHotChatBallProgressView_MY7 *)progressView {
    if (!_progressView) {
        _progressView = [[QX9_GCHotChatBallProgressView_MY7 alloc] init];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(wakeupAction)];
        [_progressView addGestureRecognizer:tapGesture];
        _progressView.userInteractionEnabled = NO;
    }
    return _progressView;
}

@end
