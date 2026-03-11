//
//  MWPageState.h
//  MWPageState
//
//  Created by alfie on 2021/7/13.
//
//  默往 页面状态控制组件
//  Version：1.3.2
//  1、修复图片按钮点击无响应的问题

#import <UIKit/UIKit.h>

@class MWPageStateMaker;

/// 页面状态的类型，默认提供了8种状态类型，如果想扩展类型，也可以自行添加
typedef NSInteger MWPageState;
/*! 默认状态，隐藏 */
static MWPageState const MWPageStateHidden = 0;
/*! 加载中 */
static MWPageState const MWPageStateLoading = 1;
/*! 空数据 */
static MWPageState const MWPageStateEmptyData = 2;
/*! 网络问题导致不可达 */
static MWPageState const MWPageStateNetworkUnreachable = 3;
/*! 服务器问题导致不可达 */
static MWPageState const MWPageStateServiceUnreachable = 4;
/*! 请求失败 */
static MWPageState const MWPageStateFailed = 5;
/*! 请求的数据不存在 */
static MWPageState const MWPageStateNotFound = 6;
/*! 需要登录 */
static MWPageState const MWPageStateNeedsLogin = 7;


typedef void(^MWPageStateBtnAction)(MWPageState);
typedef void(^MWPageStateBtnConfig)(UIButton *);

@protocol MWPageStateMakerDelegate <NSObject>

@optional;

/// 配置全局默认的状态样式
+ (MWPageStateMaker *)makerForPageState:(MWPageState)state;

/// 返回网络请求是否成功
+ (BOOL)isNetworkSuccessForPageStateCode:(NSInteger)code userInfo:(NSDictionary *)userInfo;

/// 返回当前网络是否可用
+ (BOOL)networkUnreachableForPageState;

/// 返回当前服务器是否可用
+ (BOOL)serviceUnreachableForPageStateCode:(NSInteger)code userInfo:(NSDictionary *)userInfo;

/// 返回当前是否需要登录
+ (BOOL)needsLoginForPageStateCode:(NSInteger)code userInfo:(NSDictionary *)userInfo;

/// 返回是否数据不存在
+ (BOOL)isNotFoundForPageStateCode:(NSInteger)code userInfo:(NSDictionary *)userInfo;

@end


@protocol MWPageStateDelegate <NSObject>

@optional;

/// 按钮点击事件回调，优先级大于Block
- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state;

/// page空白处（除按钮以外）点击事件回调
- (void)pageView:(UIView *)pageView tapActionForPageState:(MWPageState)state;

/// 配置状态样式
- (void)pageStateMaker:(MWPageStateMaker *)make willSetPageState:(MWPageState)state;

@end



@interface MWPageStateMaker : NSObject

/**
 * @brief 全局代理
 */
@property (class) Class <MWPageStateMakerDelegate> makerDelegate;

/**
 * @brief 设置自定义的loading
 */
- (MWPageStateMaker * (^)(UIView *))loadingView;

/**
 * @brief 设置背景色
 */
- (MWPageStateMaker * (^)(UIColor *))backgroundColor;

/**
 * @brief 设置是否跟随滚动，默认true，只有ScrollView设置有效
 */
- (MWPageStateMaker * (^)(BOOL))scrollEnable;


#pragma mark - 标题配置

/**
 * @brief 设置标题
 */
- (MWPageStateMaker * (^)(NSString *))title;

/**
 * @brief 设置标题颜色
 */
- (MWPageStateMaker * (^)(UIColor *))titleColor;

/**
 * @brief 设置标题字体
 */
- (MWPageStateMaker * (^)(UIFont *))font;


#pragma mark - 图片配置

/**
 * @brief 设置图片
 */
- (MWPageStateMaker * (^)(UIImage *))image;

/**
 * @brief 设置图片大小
 */
- (MWPageStateMaker * (^)(CGSize))imageSize;


#pragma mark - 按钮配置，按钮的点击事件优先级：1、代理  2、action (Block)
/**
 * @brief 直接获取按钮，进行自定义设置
 */
- (MWPageStateMaker * (^)(MWPageStateBtnConfig))btnConfig;

/**
 * @brief 设置按钮内容图片
 */
- (MWPageStateMaker * (^)(UIImage *))btnImage;

/**
 * @brief 设置按钮背景图片
 */
- (MWPageStateMaker * (^)(UIImage *))btnBackgroundImage;

/**
 * @brief 设置按钮背景色
 */
- (MWPageStateMaker * (^)(UIColor *))btnBackgroundColor;

/**
 * @brief 设置按钮边框颜色
 */
- (MWPageStateMaker * (^)(UIColor *))btnBorderColor;

/**
 * @brief 设置按钮边框宽度
 */
- (MWPageStateMaker * (^)(CGFloat))btnBorderWidth;

/**
 * @brief 设置按钮圆角
 */
- (MWPageStateMaker * (^)(CGFloat))btnCornerRadius;

/**
 * @brief 设置按钮标题
 */
- (MWPageStateMaker * (^)(NSString *))btnTitle;

/**
 * @brief 设置按钮标题颜色
 */
- (MWPageStateMaker * (^)(UIColor *))btnTitleColor;

/**
 * @brief 设置按钮标题字体
 */
- (MWPageStateMaker * (^)(UIFont *))btnTitleFont;

/**
 * @brief 设置按钮点击事件的Block，如果已经实现了 <btnActionForPageState：> 代理方法，则Block无效
 */
- (MWPageStateMaker * (^)(MWPageStateBtnAction))btnAction;


#pragma mark - 布局配置

/**
 * @brief 设置内容的内间距，默认（0，25，0，25），并居中对齐
 */
- (MWPageStateMaker * (^)(UIEdgeInsets))contentInsets;

/**
 * @brief 设置按钮自适应的内间距，默认（5，15，5，15），如果设置了按钮大小，则该方法无效
 */
- (MWPageStateMaker * (^)(UIEdgeInsets))btnInsets;

/**
 * @brief 设置按钮大小，如果不设置默认根据按钮标题自适应
 */
- (MWPageStateMaker * (^)(CGSize))btnSize;

/**
 * @brief 设置图片与标题的间距，默认10
 */
- (MWPageStateMaker * (^)(CGFloat))image_space_title;

/**
 * @brief 设置标题与按钮的间距，默认20
 */
- (MWPageStateMaker * (^)(CGFloat))title_space_btn;

/**
 * @brief 设置整体偏移，默认（0，0）
 */
- (MWPageStateMaker * (^)(CGPoint))offset;



@end



@interface UIView (MWPageState) <MWPageStateDelegate>

/**
 * @brief 页面状态
 */
@property (nonatomic, assign) MWPageState  pageState;

/**
 * @brief 设置pageState代理，默认为当前View所在的控制器
 */
@property (nonatomic, strong) id <MWPageStateDelegate>    pageStateDelegate;

/**
 * @brief 配置指定状态，如果传的状态是自定义类型，会自动添加状态，支持链式编程
 *
 * @example self.makePageState(MWPageStateEmptyData).title(@"暂无数据").image([UIImage imageNamed:@"xxx"]);
 */
- (MWPageStateMaker * (^)(MWPageState))makePageState;

/**
 * @brief 页面状态同步接口请求结果
 *
 * @param code     网络请求返回的code
 * @param hasData  当前页面是否有数据
 * @param userInfo 自定义信息，用于传入代理方法中，方便判断结果
 *
 * @discussion
 * 使用场景：刚进入页面时页面处于Loading状态并请求数据，请求结束后根据接口返回数据可能展示各种不同的页面状态
 * 如果需要展示的状态有很多，开发者可能需要写很多判断代码，为了简化这个过程，可以直接调用该方法进行设置页面状态
 * 前提是实现 <MWPageStateMakerDelegate> 代理，则 MWPageState 会根据以下参数自动更新状态
 *
 * 接口请求结束后，MWPageState的自动更新流程如下
 * 1、如果hasData为true，代表有数据，则会自动设置状态为<MWPageStateHidden>
 * 2、如果hasData为false，代表空数据，此时会调用代理方法<isNetworkSuccessForPageStateCode:userInfo:> 判断网络请求是否成功
 * 3、如果网络请求成功，自动设置状态为<MWPageStateEmptyData>
 * 4、如果网络请求失败，此时会调用代理方法<networkUnreachableForPageState> 判断网络是否可用
 * 5、如果网络不可用，自动设置状态为<MWPageStateNetworkUnreachable>
 * 6、如果网络可用，此时会调用代理方法<serviceUnreachableForPageStateCode:userInfo:> 判断服务器是否可用
 * 7、如果服务器不可用，自动设置状态为<MWPageStateServiceUnreachable>
 * 8、如果服务器可用，此时会调用代理方法<needsLoginForPageStateCode:userInfo:> 判断是否需要登录
 * 9、如果需要登录，自动设置状态为<MWPageStateNeedsLogin>
 * 10、如果不需要登录，此时会调用代理方法<isNotFoundForPageStateCode:userInfo:> 判断是否数据不存在
 * 11、如果数据不存在，自动设置状态为<MWPageStateNotFound>
 * 12、如果不是数据不存在，自动设置状态为<MWPageStateFailed>
 */
- (void)setPageStateWithResponseCode:(NSInteger)code hasData:(BOOL)hasData userInfo:(NSDictionary *)userInfo;

/**
 * @brief 更新状态样式
 *
 * @discussion
 * 通常一个状态更新样式不需要调用reloadPageState:，MWPageState会在每次更新状态时，同步更新样式
 * 但如果状态没有发生改变，而样式需要更新，此时需要调用一次reloadPageState:来主动更新UI
 */
- (void)reloadPageState:(MWPageState)pageState;

@end



@interface UITableView (MWPageState)

/*!
 * @brief 刷新列表时是否自动更新页面状态，默认false
 *
 * @note 如果设置为true，则在刷新列表时如果数据为空，会自动设置状态为 MWPageStateEmptyData，如果有数据，则会隐藏
 */
@property (nonatomic, assign) BOOL            updatePageStateWhenReload;

@end



@interface UICollectionView (MWPageState)

/*!
 * @brief 刷新列表时是否自动更新页面状态，默认false
 *
 * @note 如果设置为true，则在刷新列表时如果数据为空，会自动设置状态为 MWPageStateEmptyData，如果有数据，则会隐藏
 */
@property (nonatomic, assign) BOOL            updatePageStateWhenReload;

@end
