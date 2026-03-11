//
//  GCFUBeautySettingViewController.m
//  GCRtc
//
//  Created by alfie on 2022/5/27.
//
#import "GCFUBeautySettingViewController.h"
#import <AgoraRtcKit/AgoraRtcEngineKit.h>
#import <AGMRenderer/AGMRenderer.h>
#import <YYCategories/NSString+YYAdd.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import "GCRtcClient+Extension.h"
#import "GCFUBeautyBottomBar.h"
#import "QX9_GCPlistInfo_MY7.h"
#import <FURenderKit/FURenderKit.h>

@interface GCFUBeautySettingViewController () <GCFUBeautyBottomBarDelegate, MWSliderDelegate, GCRtcEngineDelegate>

/** 音视频引擎 */
//@property (nonatomic, strong) QX9_GCRtcEngine_MY7           *engine;

/** 预览画面容器 */
//@property (nonatomic, strong) UIView                *preView;

/// 渲染视图
@property (nonatomic, strong) FUGLDisplayView *renderView;

/** GCFUBeautyBottomBar */
@property (nonatomic, strong) GCFUBeautyBottomBar   *bottomBar;

/** 数据源  */
@property (nonatomic, strong) GCBeautyModel         *data;

/** 记录md5，判断是否有修改 */
@property (nonatomic, copy) NSString                *md5Str;

/** 记录页面释放时，是否销毁engine */
@property (nonatomic, assign) BOOL                  shouldDestroyEngine;

/** 防止 slider 值变化重复处理 */
@property (nonatomic, assign) float                  lastSliderValue;

@end


@implementation GCFUBeautySettingViewController

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    self.removeOtherSameControllers = YES;
    self.shouldDestroyEngine = YES;
    self.view.backgroundColor = UIColor.blackColor;
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] style:(UIBarButtonItemStylePlain) target:self action:@selector(popAction)];
    self.navigationItem.leftBarButtonItem.tintColor = UIColor.whiteColor;
    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionDisable;
    
    // 初始化数据
    [self configData];
   
    
    // 添加音视频开始的通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rtcCallStart) name:GCNotification_RtcCallStart object:nil];
    
    // 相机权限判断
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Camera];
    if (!permission) {
        [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Camera completion:^(BOOL granted, BOOL firstTime) {
            if (!granted) {
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相机。点击“设置”前往系统设置允许%@访问您的相机",kAppName,kAppName];
                
                MWAlerterMaker *maker = [MWAlerterMaker alertTitle:nil msg:msg leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
                    [self.navigationController popViewControllerAnimated:YES];
                    
                }  rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                    [GCModuleService openAppSetting];
                } hideWhenTouchOutside:NO];
                maker.superView = self.view;
                [MWAlerter alertMaker:maker];
            }else{
                // 预览画面
                [self configUI];
            }
        }];
    }else{
        [self configUI];
    }
}

- (void)popAction {
    [self.data resetData];
    if ([self.data.yy_modelToJSONString.md5String isEqualToString:self.md5Str]) {
        [self.navigationController popViewControllerAnimated:YES];
    } else {
        MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"保存美颜设置" msg:@"美颜设置已发生了修改，是否需要保存？" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
            [self.navigationController popViewControllerAnimated:YES];
        } rightTitle:@"保存" rightAction:^(MWAlerter *alerter) {
            MWCache.beauty = self.data;
            [self.data resetData];
            NSString *beautyString = self.data.yy_modelToJSONString;
            [[[self.api makeHudOption:(MWProgressHudOptionOnlyHud)] makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    MWToast.showMsg(@"美颜设置保存成功");
                    [self.navigationController popViewControllerAnimated:YES];
                } else {
                    MWToast.showMsg(@"网络异常，保存失败");
                }
            }] updateBeautySetting:beautyString];
        } hideWhenTouchOutside:NO];
        maker.superView = self.view;
        [MWAlerter alertMaker:maker];
    }
}

/// 退出页面，不管是否保存，都更新下相芯SDK的美颜设置
- (void)dealloc {
    if (self.shouldDestroyEngine) {
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            [GCRtcModuleService updateBeauty:GCBeautyModel.getCurrentBeauty makeup:GCBeautyModel.getCurrentMakeup];
        });
    }
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self startCameraWithRenderView:self.renderView];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self stopCamera];
    [self resetCameraFocusAndExposureMode];
}

- (void)stopCamera {
    [[FURenderKit shareRenderKit] stopInternalCamera];
    [FURenderKit shareRenderKit].glDisplayView = nil;
}

- (void)resetCameraFocusAndExposureMode {
    if (![FURenderKit shareRenderKit].captureCamera) {
        return;
    }
    [[FURenderKit shareRenderKit].captureCamera resetFocusAndExposureModes];
}

#pragma mark - notification


#pragma mark - ui

- (void)configData
{
    [self.data updateData];
    [self.data resetFuBeauty];
    self.md5Str = self.data.yy_modelToJSONString.md5String;
}

- (void)configUI
{
    [self.view addSubview:self.renderView];
    [self.view addSubview:self.bottomBar];
}

- (void)startCameraWithRenderView:(FUGLDisplayView *)renderView {
    // 需要音频轨道
    [FURenderKit shareRenderKit].internalCameraSetting.needsAudioTrack = YES;
    [[FURenderKit shareRenderKit] startInternalCamera];
    [FURenderKit shareRenderKit].glDisplayView = renderView;
}



#pragma mark -
#pragma mark - Getters

- (GCFUBeautyBottomBar *)bottomBar
{
    if (!_bottomBar) {
        _bottomBar = [[GCFUBeautyBottomBar alloc] initWithFrame:(CGRectMake(0, Screen_H - 220 - SafeArea_H, Screen_W, 220 + SafeArea_H))];
        _bottomBar.delegate = self;
        _bottomBar.slider.delegate = self;
        // iOS 26 兼容性修复：添加 target-action 监听作为备用方案
        // 因为 delegate 回调在新系统上可能失效
        [_bottomBar.slider addTarget:self action:@selector(sliderValueChangedAction:) forControlEvents:UIControlEventValueChanged];
        [_bottomBar attachData:self.data];
        // 初始化 lastSliderValue，避免首次滑动被误判为重复
        self.lastSliderValue = _bottomBar.slider.value;
    }
    return _bottomBar;
}

- (FUGLDisplayView *)renderView {
    if (!_renderView) {
        _renderView = [[FUGLDisplayView alloc] initWithFrame:self.view.bounds];
       // UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(renderViewTapAction:)];
       // [_renderView addGestureRecognizer:tap];
    }
    return _renderView;
}



/// 美颜数据
- (GCBeautyModel *)data {
    if (!_data) {
        _data = MWCache.beauty;
    }
    return _data;
}


#pragma mark - GCBeautyBottomBarDelegate
/// 切换segment
- (void)bottomBar:(GCFUBeautyBottomBar *)bottomBar didSelectedSegmentAtIndex:(NSInteger)index {
    self.data.selectedSegmentIndex = index;
    [self.bottomBar attachData:self.data];
    [self.bottomBar scrollToSelectedItem];
}

/// 切换item
- (void)bottomBar:(GCFUBeautyBottomBar *)bottomBar didSelectedItemAtIndex:(NSInteger)index {
    // 开关未打开
    if (!self.data.beautyEnable) {
        [self alertOpenBeautyTip];
        return;
    }
    NSInteger lastIndex = self.data.selectedItemIndex;
    if (index == lastIndex) return;
    NSArray <GCBeautyItemModel *> *items = self.data.selectedItems;
    GCBeautyItemModel *item = items[lastIndex];
    GCBeautyItemModel *selectedItem = items[index];
    item.isSelected = NO;
    selectedItem.isSelected = YES;
    switch (self.data.selectedSegmentIndex) {
        case GCBeautyTypeShape:
            self.data.selectedShapeIndex = index;
            break;
        case GCBeautyTypeMakeup:
            // 妆容切换时需要更新
            self.data.selectedMakeupIndex = index;
            [self.data updateFuMakeupItem:selectedItem];
            break;
        case GCBeautyTypeFilter:
            // 滤镜切换时需要更新
            self.data.selectedFilterIndex = index;
            [self.data updateFuFilterItem:selectedItem];
            break;
        default:
            self.data.selectedSkinIndex = index;
            break;
    }
    [self.bottomBar attachData:self.data];
}

/// 点击重置按钮
- (void)resetActionOnBottomBar:(GCFUBeautyBottomBar *)bottomBar {
    // 开关未打开
    if (!self.data.beautyEnable) {
        [self alertOpenBeautyTip];
        return;
    }
    GCBeautyModel *data = GCBeautyModel.new;
    data.selectedSegmentIndex = self.data.selectedSegmentIndex;
    data.selectedSkinIndex = self.data.selectedSkinIndex;
    data.skinItems.firstObject.isSelected = NO;
    data.skinItems[data.selectedSkinIndex].isSelected = YES;
    data.selectedShapeIndex = self.data.selectedShapeIndex;
    data.shapeItems.firstObject.isSelected = NO;
    data.shapeItems[data.selectedShapeIndex].isSelected = YES;
    data.beautyEnable = self.data.beautyEnable;
    self.data = data;
    [self.bottomBar attachData:self.data];
    [self.data resetFuBeauty];
    MWToast.userInteractionEnabled(YES).showMsg(@"美颜设置已重置");
}

/// 点击保存按钮
- (void)saveActionOnBottomBar:(GCFUBeautyBottomBar *)bottomBar {
    MWCache.beauty = self.data;
    [self.data resetData];
    NSString *beautyString = self.data.yy_modelToJSONString;
    if ([beautyString.md5String isEqualToString:self.md5Str]) {
        // 如果没发生变化，直接提示成功
        MWToast.userInteractionEnabled(YES).showMsg(@"美颜设置保存成功");
        [self.navigationController popViewControllerAnimated:YES];
        return;
    }
    __weak typeof(self) weakSelf = self;
    [[[self.api makeHudOption:(MWProgressHudOptionOnlyHud)] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            MWToast.userInteractionEnabled(YES).showMsg(@"美颜设置保存成功");
            [weakSelf.navigationController popViewControllerAnimated:YES];
        } else {
            MWToast.userInteractionEnabled(YES).showMsg(@"网络异常，保存失败");
        }
    }] updateBeautySetting:beautyString];
}

/// 点击开关按钮
- (void)switchActionOnBottomBar:(GCFUBeautyBottomBar *)bottomBar {
    self.data.beautyEnable = !self.data.beautyEnable;
    [self.bottomBar attachData:self.data];
    if (self.data.beautyEnable) {
        [GCRtcModuleService updateBeauty:self.data.beauty makeup:self.data.fuMakeup];
        MWToast.userInteractionEnabled(YES).showMsg(@"美颜效果已开启");
    } else {
        [GCRtcModuleService updateBeauty:nil makeup:nil];
        MWToast.userInteractionEnabled(YES).showMsg(@"美颜效果已关闭");
    }
}


#pragma mark - MWSliderDelegate
///// 拖动slider参数变化
//- (void)endTouchSlider:(MWSlider *)slider {
//    GCBeautyItemModel *item = self.data.selectedItems[self.data.selectedItemIndex];
//    item.value = slider.value * item.ratio;
//    [self updateBeautyItem:item];
//}

/// 值发生变化回调
- (void)slider:(MWSlider *)slider valueDidChange:(float)value {
    [self handleSliderValueChange:slider];
}

/// iOS 26 兼容性修复：target-action 方式监听值变化
- (void)sliderValueChangedAction:(MWSlider *)slider {
    [self handleSliderValueChange:slider];
}

/// 统一处理 slider 值变化的逻辑
- (void)handleSliderValueChange:(MWSlider *)slider {
    // 防止重复处理：如果值没有变化，直接返回
    if (fabs(slider.value - self.lastSliderValue) < 0.0001) {
        return;
    }
    self.lastSliderValue = slider.value;
    
    GCBeautyItemModel *item = self.data.selectedItems[self.data.selectedItemIndex];
    item.value = slider.value * item.ratio;
    [self.data updateFuBeautyItem:item];
}


#pragma mark - 弹出打开美颜开关的提示
- (void)alertOpenBeautyTip {
    // 构造Style
    MWMenuStyle *style = MWMenuStyle.new;
    style.contentSize = CGSizeMake(68, 27);
    style.backgroundImage = [GCRtcModuleService imageNamed:@"beauty_switch"];
    style.offset = CGPointMake(0, -2);
    style.duration = 3;
    [MWAlerter alertMenuItems:@[[MWMenuItem itemWithTitle:@"" image:nil target:nil selector:nil userInfo:nil]] style:style anchorView:self.bottomBar.switchBtn];
}


#pragma mark - 音视频开始的停止，退出页面
- (void)rtcCallStart {
    self.shouldDestroyEngine = NO;
    // 通话开始，不会保存美颜设置直接退出，此时需要恢复到上一次的美颜参数
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        [GCRtcModuleService updateBeauty:GCBeautyModel.getCurrentBeauty makeup:GCBeautyModel.getCurrentMakeup];
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // 移除页面
        if (self.navigationController.childViewControllers.lastObject == self) {
            [self.navigationController popViewControllerAnimated:NO];
        } else {
            NSMutableArray *childViewControllers = self.navigationController.childViewControllers.mutableCopy;
            if ([childViewControllers containsObject:self]) {
                [childViewControllers removeObject:self];
                self.navigationController.viewControllers = childViewControllers;
            }
        }
    });
}


@end

