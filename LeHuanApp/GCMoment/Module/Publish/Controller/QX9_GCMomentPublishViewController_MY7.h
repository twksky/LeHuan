//
//  GCMomentPublishViewController.h
//  GCMoment
//
//  Created by 桓征 on 2022/1/12.
//
//  动态发布控制器

#import "LHOCBaseViewController.h"
#import <Photos/Photos.h>

@interface QX9_GCMomentPublishViewController_MY7 : LHOCBaseViewController
//选择好的图片
@property (nonatomic, strong) NSMutableArray<UIImage *> *selectedPhotos;
//选择好的图片asset
@property (nonatomic, strong) NSMutableArray *selectedAssets;
//视频封面
@property (nonatomic, strong) UIImage *videoCover;
//视频asset
@property (nonatomic, strong) PHAsset *videoAsset;
@end

