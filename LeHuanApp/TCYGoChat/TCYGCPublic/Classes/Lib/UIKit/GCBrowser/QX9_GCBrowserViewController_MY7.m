//
//  GCBrowserViewController.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/24.
//

#import "QX9_GCBrowserViewController_MY7.h"

#import <AFBrowser/AFBrowserCollectionViewCell.h>
#import <AFBrowser/AFBrowserTransformer.h>

@interface QX9_GCBrowserViewController_MY7 ()<AFBrowserDelegate>

@property (nonatomic, strong) NSMutableArray <QX9_GCBrowserItemModel_MY7 *>  * browseImageModels;
/**< 想要浏览的照片数据模型 */
@property (nonatomic, strong,) NSArray  * cusModels;

@property (nonatomic, strong) AFBrowserVideoItem * videoItem;

@end

@implementation QX9_GCBrowserViewController_MY7
- (instancetype)initUnique {
    self = [super init];
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
}
#pragma mark - Event
/// 打开图片浏览器，并浏览图片
+ (instancetype)browseImageModels:(NSArray <QX9_GCBrowserItemModel_MY7 *> *)browseImageModels index:(NSInteger)index type:(AFBrowserType)type {
    QX9_GCBrowserViewController_MY7 * browser = [[QX9_GCBrowserViewController_MY7 alloc] initUnique];
    browser.configuration.selectedIndex = index;
    browser.configuration.delegate = browser;
    browser.configuration.browserType = type;
    browser.configuration.pageControlType = AFPageControlTypeText;
    
    browser.browseImageModels = [NSMutableArray arrayWithArray:browseImageModels];
    
    
    [browser reloadData];
    
    [browser browse];
    return browser;
}

/// 打开图片浏览器，并浏览图片
+ (instancetype)browseImageModels:(NSArray <QX9_GCBrowserItemModel_MY7 *> *)browseImageModels index:(NSInteger)index {
    return [self browseImageModels:browseImageModels index:index type:AFBrowserTypeDefault];
}

/// 打开图片浏览器，并浏览图片
+ (instancetype)browseImageUrls:(NSArray <NSString *> *)browseImageUrls index:(NSInteger)index {
    NSMutableArray * imgItemArr = [NSMutableArray array];
    for (NSString * imgUrl in browseImageUrls) {
        QX9_GCBrowserItemModel_MY7 * imgItem = [QX9_GCBrowserItemModel_MY7 new];
        imgItem.imgUrl = imgUrl;
        imgItem.type = GCBrowserTypePhoto;
        [imgItemArr addObject:imgItem];
    }
    return [self browseImageModels:imgItemArr index:index];
}

/// 打开图片浏览
/// @param cusModelArr 数据
/// @param imgKey 图片key
/// @param index 索引
/// @param type 显示类型
+ (instancetype)browseCusModels:(NSArray *)cusModelArr imgKey:(NSString *)imgKey index:(NSInteger)index type:(AFBrowserType)type {
    
    NSMutableArray * imgItemArr = [NSMutableArray array];
    
    NSArray * imgUrlsArr = [cusModelArr valueForKeyPath:imgKey];
    for (NSString * imgUrl in imgUrlsArr) {
        QX9_GCBrowserItemModel_MY7 * imgItem = [QX9_GCBrowserItemModel_MY7 new];
        imgItem.imgUrl = imgUrl;
        [imgItemArr addObject:imgItem];
    }
    QX9_GCBrowserViewController_MY7 * browser = [self browseImageModels:imgItemArr index:index type:type];
    browser.configuration.pageControlType = AFPageControlTypeText;
    browser.cusModels = cusModelArr;
    return browser;
    
}

/// 打开视频浏览器
+ (instancetype)browseVideoModels:(NSArray <QX9_GCBrowserItemModel_MY7 *> *)browseVideoModels index:(NSInteger)index {
    
    QX9_GCBrowserViewController_MY7 * browser = [[QX9_GCBrowserViewController_MY7 alloc] initUnique];
    browser.configuration.selectedIndex = index;
    browser.configuration.delegate = browser;
    browser.configuration.browserType = AFBrowserTypeDefault;
    
    browser.browseImageModels = [NSMutableArray arrayWithArray:browseVideoModels];
    
    [browser reloadData];
    
    [browser browse];
    return browser;
    
}

/// 打开视频&&图片浏览
+ (instancetype)browseImageAndVideoModels:(NSArray <QX9_GCBrowserItemModel_MY7 *> *)browseModels index:(NSInteger)index type:(AFBrowserType)type {
    QX9_GCBrowserViewController_MY7 * browser = [[QX9_GCBrowserViewController_MY7 alloc] initUnique];
    browser.configuration.selectedIndex = index;
    browser.configuration.delegate = browser;
    browser.configuration.browserType = type;
    browser.configuration.pageControlType = AFPageControlTypeText;
    browser.configuration.playOption = AFBrowserPlayOptionAutoPlay;
    browser.browseImageModels = [NSMutableArray arrayWithArray:browseModels];
    
    [browser reloadData];
    [browser browse];
    return browser;
}

/// 关闭图片浏览器
- (void)close {
    !self.didDismissHandler ?: self.didDismissHandler();
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)removeIndexItem:(NSInteger)index {
    [self.browseImageModels removeObjectAtIndex:index];
}

#pragma mark - AFBrowserDelegate
/**
 * @brief 必须实现， 返回item的数量
 */
- (NSInteger)numberOfItemsInBrowser:(AFBrowserViewController *)browser {
    NSMutableArray *borswerImageModels = self.browseImageModels;
    return borswerImageModels.count;
}

/**
 * @brief 删除模式下，返回删除按钮图片
 *
 * @discussion
 * 在该方法中返回图片，可自定义删除按钮样式
 * 隐藏按钮： return nil;
 * 使用默认图片：return defaultImage;
 */
- (UIImage *)browser:(AFBrowserViewController *)browser imageForDeleteBtnAtIndex:(NSInteger)index defaultImage:(UIImage *)defaultImage {
    if (self.imageForDeleteBtnHandler) {
        return self.imageForDeleteBtnHandler(index,defaultImage);
    }
    return defaultImage;
}


/**
 * @brief 构造item数据源
 * @note  内部会自动缓存item，
 */
- (AFBrowserItem *)browser:(AFBrowserViewController *)browser itemForBrowserAtIndex:(NSInteger)index {
    NSMutableArray *borswerImageModels = self.browseImageModels;
    QX9_GCBrowserItemModel_MY7 *imageModel = borswerImageModels[index];
    if (imageModel.type == GCBrowserTypePhoto) {
        id image;
        if (imageModel.imgUrl) {
            image = imageModel.imgUrl;
        } else {
            image = imageModel.defaultImg;
        }
        
        return [AFBrowserItem itemWithImage:image coverImage:nil width:0 height:0 size:0];
    } else {
        if (!self.videoItem) {
            self.videoItem = [AFBrowserItem itemWithVideo:imageModel.src coverImage:imageModel.coverUrl duration:imageModel.duration width:imageModel.width height:imageModel.height];
            self.videoItem.loop = YES;
            self.videoItem.videoControlEnable = YES;
            self.videoItem.coverContentMode = UIViewContentModeScaleAspectFill;
        }
        return self.videoItem;
    }
   
}

//- (void)browser:(AFBrowserViewController *)browser willDisplayCell:(UICollectionViewCell *)cell forItemAtIndex:(NSInteger)index {
//    if ([cell isKindOfClass:[AFBrowserCollectionViewCell class]]) {
//        AFBrowserCollectionViewCell *browseCell = (AFBrowserCollectionViewCell *)cell;
//        browseCell.imageView.contentMode = UIViewContentModeScaleAspectFill;
//    }
//
//}

/**
 * @brief 长按cell事件
 *
 * @param index 触发长按的index
 */
- (void)browser:(AFBrowserViewController *)browser longPressActionAtIndex:(NSInteger)index {
    
}

/**
 * @brief 返回转场的View
 * @note  如果是图片的类型，应该返回该图片所在的UIImageView
 * @note  如果是视频的类型，应该返回视频播放器的容器View
 */
- (UIView *)browser:(AFBrowserViewController *)browser viewForTransitionAtIndex:(NSInteger)index {
    if (self.getTransitionViewBlock != nil) {
        UIView *view = self.getTransitionViewBlock(index);
        return view;
    } else {
        UIView *view = [UIView new];
        view.backgroundColor = [UIColor lightGrayColor];
        return view;
    }
}

- (void)browser:(AFBrowserViewController *)browser deleteActionAtIndex:(NSInteger)index completionDelete:(void (^)(void))completionDelete {
    
    
    !self.deleteBlk?:self.deleteBlk(self.cusModels[index],index,completionDelete);
}

- (void)viewDidDisappearBrowser:(AFBrowserViewController *)browser {
    !self.didDismissHandler ?: self.didDismissHandler();
}


@end
