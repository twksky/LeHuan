//
//  MWAlerter+GCExtension.h
//  GCPublic
//
//  Created by alfie on 2022/1/22.
//
//  MWAlerter扩展

#import <MWAlerter/MWAlerter.h>
#import "QX9_GCShareItem_MY7.h"
#import "GCDefines_Enum.h"

@class GCGiftAlertViewModel, AFBrowserViewController, GCConversation,GCRechargeModel;

typedef NS_ENUM(NSInteger,GCVersionAlertType)
{
    GCVersionAlertTypeUpdate, //升级
    GCVersionAlertTypeForceUpdate, //强制升级
};


typedef void(^MWAlerterSelectedDatePickerHandler)(MWAlerter *alerter, NSString *date);

/**
 *  资料编辑pickerview选中的数据
 */
typedef void(^MWAlerterPickerSelectedStringHandler)(MWAlerter *alerter, NSString *selectString);
/**
 *  bottomAction
 */
typedef void(^MWAlerterBottomActionHandler)(MWAlerter *alerter);
typedef void(^MWAlerterInputTextViewHandler)(MWAlerter *alerter, UITextView *textView);

/// 图片视频浏览器的长按弹窗事件
typedef NSString *MWAlertBrowserAction NS_STRING_ENUM;
static MWAlertBrowserAction const MWAlertBrowserAction_Save = @"保存";
static MWAlertBrowserAction const MWAlertBrowserAction_SaveVideo = @"下载保存";
static MWAlertBrowserAction const MWAlertBrowserAction_SendToFriend = @"发送给好友";
static MWAlertBrowserAction const MWAlertBrowserAction_Report = @"举报";


@interface MWAlerter (GCExtension)

/// 弹出日期选择器
+ (instancetype)alertDatePickerTitle:(NSString *)title selectedAction:(MWAlerterSelectedDatePickerHandler)selectedAction;

/// 弹出输入框样式
+ (MWAlerterMaker *)alertInputTextView:(void (^)(UITextView *textView))textViewConfiguration title:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterInputTextViewHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterInputTextViewHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

/// 弹窗送礼物弹窗
/// @param viewModel 弹窗对应model
+ (instancetype)alertGiftViewWithViewModel:(GCGiftAlertViewModel *)viewModel;

/// 性别选择弹窗
+ (instancetype)alertSexPickerWithselectedAction:(MWAlerterSelectedDatePickerHandler)selectedAction;

/// 浏览图片视频时的长按弹窗
+ (instancetype)alertBrowserVc:(AFBrowserViewController *)browserVc itemIndex:(NSInteger)itemIndex title:(NSString *)title actions:(NSArray <MWAlertBrowserAction>*)actions currentConversation:(GCConversation *)currentConversation;


/// 余额不足弹窗
/// @param frontPage 前置页面
/// @param fake 是否非氪（总金币）金币不足弹窗
+ (instancetype)alertBalanceNotEnoughWithFrontPage:(NSString *)frontPage isFake:(BOOL)fake;

/// 余额不足弹窗
/// @param frontPage 前置页面
/// @param isFake 是否非氪（总金币）金币不足弹窗
/// @param completion 回调
+ (instancetype)alertBalanceNotEnoughWithFrontPage:(NSString *)frontPage isFake:(BOOL)isFake completion:(void(^_Nullable)(BOOL isSuccess, NSString *_Nullable error))completion;

/// 余额不足弹窗
/// @param entrance 入口枚举
/// @param isFake 是否非氪（总金币）金币不足弹窗
/// @param userInfo 自定义参数
/// @param completion 回调
+ (instancetype)alertBalanceNotEnough:(GCBalanceAlerterEntrance)entrance isFake:(BOOL)isFake userInfo:(NSDictionary *)userInfo completion:(void(^_Nullable)(BOOL isSuccess, NSString *_Nullable error))completion;

/// 提示+textview
+ (instancetype)alertTextViewWithMsg:(NSString *)msg okAction:(void(^)(NSString *text))okAction closeAction:(void(^)(void))closeAction;

/// 展示title msg 关闭按钮 （公告弹窗）
/// @param title title
/// @param des mas
/// @param image 占位图
/// @param placeMsg 占位文字
/// @param closeAction close
+ (instancetype)alertCloseWithTitle:(NSString *)title des:(NSString *)des placeholderImage:(UIImage *)image placeholderMsg:(NSString *)placeMsg closeAction:(void(^)(void))closeAction;

/// 支付结果弹窗
/// @param success 是否成功
/// @param title 标题
/// @param des 描述
/// @param closeAction 点击回调
+ (instancetype)alertPaySuccess:(BOOL)success title:(NSString *)title des:(NSString *)des closeAction:(void(^)(void))closeAction;



/// 家族提示弹窗 有右上角关闭
/// @param title 标题
/// @param des 描述
/// @param  cusCenterView 自定义中间视图 , 在 描述视图底下
/// @param sureBtnText 按钮
/// @param closeAction 点击回调
+ (instancetype)alertFamilyWithTitle:(NSString *)title des:(NSString *)des cusCenterView:(UIView *)cusCenterView sureBtnText:(NSString *)sureBtnText closeAction:(void(^)(UIView * cusCenterView))closeAction;
#pragma mark -- 我的-编辑资料相关


/// 单行pickerview选择器
/// @param title title
/// @param rightTitle rightTitle
/// @param dataSourceArr dataSourceArr
/// @param selectString selectString
/// @param selectedAction selectedAction
+ (instancetype)alertSinglePickerTitle:(NSString *)title rightTitle:(NSString *)rightTitle dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString selectedAction:(MWAlerterPickerSelectedStringHandler)selectedAction;


/**
 *  编辑资料单行pickerview选择器
 *  dataSourceArr：数据源
 *  selectString：pickerview选中的数据
 */
 + (instancetype)alertEditInfoSinglePickerTitle:(NSString *)title dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString selectedAction:(MWAlerterPickerSelectedStringHandler)selectedAction;

/**
 *  编辑资料职业选择器
 *  dataSourceArr：数据源
 *  selectString：pickerview选中的数据
 */
 + (instancetype)alertEditInfoProfessionPickerTitle:(NSString *)title dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString selectedAction:(MWAlerterPickerSelectedStringHandler)selectedAction;
/**
 *  编辑资料上传头像弹窗view
 *  customView: 自定义弹窗view
 *  alertBottomAction:底部按钮事件
 */
+ (instancetype)alertEditInfoHeaderWithCustomView:(UIView *)customView alertBottomAction:(MWAlerterBottomActionHandler)alertBottomAction;

/**
 *  编辑资料删除照片二次确认
 */
+ (instancetype)alertDelImageCancelAction:(void(^)(void))cancelAction sureAction:(void(^)(void))sureAction;

#pragma mark -- 首页过滤相关
/**
 *  首页过滤单行pickerview选择器
 *  dataSourceArr：数据源
 *  selectString：pickerview选中的数据
 */
+ (instancetype)alertHomeFilterSinglePickerTitle:(NSString *)title dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString selectedAction:(MWAlerterPickerSelectedStringHandler)selectedAction;
/**
 *  首页过滤年龄选择器
 *  minAge：最小年龄
 *  maxAge：最大年龄
 */
 + (instancetype)alertHomeFilterAgePickerTitle:(NSString *)title minAge:(int)minAge maxAge:(int)maxAge selectedAction:(void(^)(int minAge,int maxAge))selectedAction;

/**
 *  首页过滤身高选择器
 *  minHeight：最小身高
 *  maxHeight：最大身高
 */
+ (instancetype)alertHomeFilterHeightPickerTitle:(NSString *)title minHeight:(int)minHeight maxHeight:(int)maxHeight selectedAction:(void(^)(int minHeight,int maxHeight))selectedAction;
/**
 *  首页过滤家乡选择器
 *  province：默认选中的省份
 *  city：默认选中的城市
 */
+ (instancetype)alertHomeFilterHometownPickerTitle:(NSString *)title province:(NSString *)province city:(NSString *)city selectedAction:(void(^)(NSString * province,NSString * city))selectedAction;
/**
 *  首页过滤所在地选择器
 *  province：默认选中的省份
 *  city：默认选中的城市
 */
+ (instancetype)alertHomeFilterLocationPickerTitle:(NSString *)title province:(NSString *)province city:(NSString *)city selectedAction:(void(^)(NSString * province,NSString * city))selectedAction;


#pragma mark -- 通过弹窗（主标题、副标题、左按钮、右按钮）
/*!
 * @brief 构造方法：通用按钮弹窗
 * @note  支持显示一个或两个按钮，左右按钮样式不同
 *
 * @param title 标题，支持NSString，NSAttributeString，UIView
 * @param msg   副标题，支持NSString，NSAttributeString，UIView
 * @param leftTitle   左边按钮标题，支持NSString，NSAttributeString
 * @param leftAction  点击左边按钮回调，默认隐藏弹窗
 * @param rightTitle  右边按钮标题，支持NSString，NSAttributeString
 * @param rightAction 点击右边按钮回调，默认隐藏弹窗
 * @param hideWhenTouchOutside 点击弹窗以外的范围是否隐藏弹窗
 */
+ (instancetype)alertCommonTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(void(^)(void))leftAction rightTitle:(NSString *)rightTitle rightAction:(void(^)(void))rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;


/// 分享底部弹窗
+ (instancetype)alertShareWithItem:(QX9_GCShareItem_MY7 *)shareItem;

#pragma mark - 版本升级
/*
 * 版本更新弹窗
 */
+ (instancetype)alertVersionWithType:(GCVersionAlertType)type title:(NSString *)title des:(NSString *)des actionBlk:(void(^)(NSInteger index))actionBlk closeBlk:(void(^)(void))closeBlk;

#pragma mark - 定位弹窗
+ (instancetype)alertLocation;

#pragma mark- 任务红包
// 任务红包奖励 任务名 奖励
+ (void)taskRedPackageAlertWithTaskName:(NSString *)taskName reward:(NSString *)reward finishTime:(int64_t)finishTime;
/// 显示任务红包领取
+ (void)showTaskRedPackageAlert;


/// 分享新人弹窗
+ (instancetype _Nullable )alertNewerView;

+ (instancetype _Nullable)alertVideoRecommendView:(nullable id)videoRecUserModel;

/// 在线公告弹窗
+ (instancetype _Nullable)alertOnlineSystemViewWithTitle:(nullable NSString *)title
                                           msg:(nullable NSString *)msg
                                      duration:(int32_t)duration;


/// 在线公告弹窗
+ (instancetype _Nullable)alertRoamProtocolView;


#pragma mark 一键搭讪
+ (void)showOneKeyAccostAlert;


// yue
+ (instancetype _Nullable)alertFirstRechargeAlertView:(nullable id)rechargeModel;

@end



