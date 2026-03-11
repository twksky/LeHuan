//
//  GCBrowserViewController.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/24.
//

#import <AFBrowser/AFBrowserViewController.h>
#import "QX9_GCBrowserItemModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCBrowserViewController_MY7 : AFBrowserViewController

/// 转场view
@property (nonatomic, copy) UIView *(^getTransitionViewBlock)(NSInteger index);
/**< 想要浏览的照片数据模型 */
@property (nonatomic, strong, readonly) NSMutableArray <QX9_GCBrowserItemModel_MY7 *>  * browseImageModels;
/**< 想要浏览的照片数据模型 */
@property (nonatomic, strong, readonly) NSArray  * cusModels;

/// 删除
@property (nonatomic, copy) void(^deleteBlk)(id item, NSInteger index,void(^completeUpdateUI)(void));
/// 结束浏览
@property (nonatomic, copy) void(^didDismissHandler)(void);

/// 删除
@property (nonatomic, copy) UIImage *_Nonnull (^imageForDeleteBtnHandler)(NSInteger index, UIImage *defaultImage);


+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)aDecoder NS_UNAVAILABLE;


#pragma mark - Event
/// 打开图片浏览器，并浏览图片
+ (instancetype)browseImageModels:(NSArray <QX9_GCBrowserItemModel_MY7 *> *)browseImageModels index:(NSInteger)index;

/// 打开图片浏览器，并浏览图片
+ (instancetype)browseImageUrls:(NSArray <NSString *> *)browseImageUrls index:(NSInteger)index;

/// 打开视频浏览器
+ (instancetype)browseVideoModels:(NSArray <QX9_GCBrowserItemModel_MY7 *> *)browseVideoModels index:(NSInteger)index;

/// 打开视频&&图片浏览
+ (instancetype)browseImageAndVideoModels:(NSArray <QX9_GCBrowserItemModel_MY7 *> *)browseModels index:(NSInteger)index type:(AFBrowserType)type;


/// 打开图片浏览
/// @param cusModelArr 数据
/// @param imgKey 图片key
/// @param index 索引
/// @param type 显示类型
+ (instancetype)browseCusModels:(NSArray *)cusModelArr imgKey:(NSString *)imgKey index:(NSInteger)index type:(AFBrowserType)type;

/// 关闭图片浏览器
- (void)close;

/// 移除数据
/// @param index 索引位置
- (void)removeIndexItem:(NSInteger)index;

@end

NS_ASSUME_NONNULL_END
