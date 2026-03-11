//
//  GCPublishPhotoView.m
//  GCMoment
//
//  Created by Yufei on 2022/2/16.
//

#import "QX9_GCPublishPhotoView_MY7.h"

#import "TZImagePickerController.h"
#import "QX9_GCPhotoItemCell_MY7.h"
#import "LxGridViewFlowLayout.h"

#import <Masonry/Masonry.h>

#import "GCPublic.h"

#import "YYCategoriesMacro.h"
#import "QX9_GCPermission_MY7.h"
#import "GCRtcModuleService.h"

@interface QX9_GCPublishPhotoView_MY7()<TZImagePickerControllerDelegate,UICollectionViewDataSource,UICollectionViewDelegate,UIActionSheetDelegate,UIImagePickerControllerDelegate,UIAlertViewDelegate,UINavigationControllerDelegate,UIGestureRecognizerDelegate> {
    
}
@property (nonatomic, strong) UICollectionView * collectionV;

@property (nonatomic, copy) void(^frameChange)(CGRect frame);

@property (nonatomic,assign) CGFloat  itemWH;
@property (nonatomic,strong) LxGridViewFlowLayout * layout;

@property (nonatomic, assign) CGRect oldFrame;

@end


@implementation QX9_GCPublishPhotoView_MY7

#pragma mark- public
/// 加载数据
/// @param selectedPhotos 数据
- (void)reloadWithDataArr:(NSMutableArray <GCPhotoListCellItem *> *)selectedPhotos {
    self.selectedPhotos = [NSMutableArray arrayWithArray:selectedPhotos];
    _layout.itemCount = self.selectedPhotos.count;
    !self.selectPhotosChangeHandler ?: self.selectPhotosChangeHandler(_selectedPhotos.count);
    [self changeFrame:selectedPhotos];
    [self.collectionV reloadData];
}

/// 重新刷新
- (void)reloadData {
    _layout.itemCount = self.selectedPhotos.count;
    [self changeFrame:self.selectedPhotos];
    [self.collectionV reloadData];
}

/// 获取图片显示的view
- (UIView *)getImageViewWithIndex:(NSInteger)index {
    if (index >= self.selectedPhotos.count) {
        return nil;
    }
    QX9_GCPhotoItemCell_MY7 *cell = (QX9_GCPhotoItemCell_MY7 *)[self.collectionV cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
    return cell.imageView;
}


#pragma mark-
- (id)initWithFrame:(CGRect)frame numOfItemInRow:(int)numOfItemInRow margin:(CGFloat)margin maxPicNum:(int)maxPicNum {
    if (self = [super initWithFrame:frame]) {
        self.numOfItemInRow = numOfItemInRow;
        self.margin = margin;
        self.maxPicNum = maxPicNum;
        //code ...
        self.frame = frame;
        
        [self collectionInit];
        self.userInteractionEnabled = YES;
    }
    return self;
}

- (id)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        //code ...
        self.frame = frame;
        [self collectionInit];
        self.userInteractionEnabled = YES;
        
    }
    return self;
}

- (void)layoutUpdate {
    if (!_layout) {
        _layout = [[LxGridViewFlowLayout alloc] init];
    }
    
    int numOfItemInRow = (_numOfItemInRow == 0)?4:_numOfItemInRow;
    _itemWH = (self.frame.size.width - 2*_margin - ((numOfItemInRow - 1)*_itemMargin))/ numOfItemInRow;
    
    CGRect currFrame = self.frame;
    currFrame.size.height = _itemWH + 2*_margin;
    self.frame = currFrame;
    
    _layout.itemSize = CGSizeMake(_itemWH, _itemWH);

    _layout.minimumInteritemSpacing = _itemMargin;
    _layout.minimumLineSpacing = _itemMargin;
    
    _layout.sectionInset = UIEdgeInsetsMake(_margin, _margin, _margin, _margin);
}

- (void)setNumOfItemInRow:(int)numOfItemInRow {
    _numOfItemInRow = numOfItemInRow;
    [self layoutUpdate];
    [_collectionV reloadData];
}
- (void)setMaxPicNum:(int)maxPicNum {
    _maxPicNum = maxPicNum;
    [self layoutUpdate];
    [_collectionV reloadData];
}
- (void)setMargin:(CGFloat)margin {
    _margin = margin;
    [self layoutUpdate];
    [_collectionV reloadData];
}
- (void)setItemMargin:(CGFloat)itemMargin {
    _itemMargin = itemMargin;
    [self layoutUpdate];
    [_collectionV reloadData];
    
}

- (void)setCanMove:(BOOL)canMove {
    _canMove = canMove;
    _layout.canMoveEnable = _canMove;
}



#pragma mark- #############照片多选############
- (void)collectionInit {
    
    self.maxPicHiddenAddBtn = YES;
    
    _selectedPhotos = [NSMutableArray array];
    [self layoutUpdate];
    
    _collectionV = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, self.frame.size.width, self.frame.size.height) collectionViewLayout:_layout];
    //    CGFloat rgb = 244 / 255.0;
    _collectionV.alwaysBounceVertical = YES;
    _collectionV.backgroundColor = [UIColor clearColor];//[UIColor colorWithRed:rgb green:rgb blue:rgb alpha:1.0];

    _collectionV.dataSource = self;
    _collectionV.delegate = self;
    _collectionV.scrollEnabled = NO;
    _collectionV.userInteractionEnabled = YES;
    //    collectionV.tag = 1000 + (int)indexPath.row;
    
    [_collectionV registerClass:[QX9_GCPhotoItemCell_MY7 class] forCellWithReuseIdentifier:@"TZTestCell"];
    
    [self addSubview:_collectionV];
    
    CGRect frame = self.frame;
    frame.size.height = _collectionV.frame.size.height;
    self.frame = frame;
    [_collectionV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.equalTo(@0);
        make.height.mas_equalTo(@(self->_collectionV.frame.size.height));
        make.bottom.mas_equalTo(self.mas_bottom);
    }];
    _collectionV.layer.masksToBounds = NO;
}

#pragma mark UICollectionView

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    
    return _selectedPhotos.count + 1;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCPhotoItemCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"TZTestCell" forIndexPath:indexPath];
    cell.videoImageView.hidden = YES;
    
    
    
    if (indexPath.row == _selectedPhotos.count) {
        
        cell.imageView.image = [UIImage imageNamed:@"moment_icon_photo_add"];
        cell.imageView.contentMode = UIViewContentModeScaleAspectFit;
        cell.deleteBtn.hidden = YES;
        
    } else {
        cell.imageView.image = _selectedPhotos[indexPath.row].localImage;
        cell.imageView.contentMode = UIViewContentModeScaleAspectFill;
        
        cell.deleteBtn.hidden = self.needShowDeleteBtn?NO:YES;
    }
    
    if (self.maxPicHiddenAddBtn) {
        //最大可选 == 选择数,隐藏添加按钮
        if (self.maxPicNum == self.selectedPhotos.count && indexPath.row == _selectedPhotos.count) {
            cell.hidden = YES;
        } else {
            cell.hidden = NO;
        }
    }
    
    cell.deleteBtn.tag = indexPath.row;
    [cell.deleteBtn addTarget:self action:@selector(deleteBtnClik:) forControlEvents:UIControlEventTouchUpInside];
    return cell;

   
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    BOOL isAddBtn = (indexPath.row == _selectedPhotos.count);
    if (isAddBtn) {
        [self pushImagePickerController];
    } else { // preview photos or video / 预览照片或者视频

        GCPhotoListCellItem * photo = _selectedPhotos[indexPath.row];
        !self.itemClickBlk?:self.itemClickBlk(photo,indexPath.row,self.selectedPhotos);
    }
}
- (void)collectionView:(UICollectionView *)collectionView itemAtIndexPath:(NSIndexPath *)sourceIndexPath didMoveToIndexPath:(NSIndexPath *)destinationIndexPath  {
    
    if (sourceIndexPath.item >= _selectedPhotos.count || destinationIndexPath.item >= _selectedPhotos.count) return;
    
    //移动过程
    id objectPhoto =  [self.selectedPhotos objectAtIndex:sourceIndexPath.row];
    [self.selectedPhotos removeObjectAtIndex:sourceIndexPath.row];
    [self.selectedPhotos insertObject:objectPhoto atIndex:destinationIndexPath.row];
    
    [collectionView reloadData];
    
}

- (BOOL)collectionView:(UICollectionView *)collectionView canMoveItemAtIndexPath:(NSIndexPath *)indexPath {
    
    if (indexPath.row == self.selectedPhotos.count) {
        return NO;
    }
     return YES;
}

#pragma mark - TZImagePickerController

/// 选择图片
- (void)pushImagePickerController {
    @weakify(self);
    [self getImagePickerWithSelectMaxCount:9 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        @strongify(self);
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowTakePicture = YES;
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.videoMaximumDuration = 60;
        imagePickerController.allowPickingMultipleVideo = NO;
        imagePickerController.autoDismiss = NO;
        imagePickerController.showSelectedIndex = YES;
        imagePickerController.ignorePreViewVideo = YES;
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        imagePickerController.allowPickingVideo = self.selectedPhotos.count == 0;
        imagePickerController.allowTakeVideo = self.selectedPhotos.count == 0;
        NSMutableArray *selectAssets = [NSMutableArray array];
        [self.selectedPhotos enumerateObjectsUsingBlock:^(GCPhotoListCellItem * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.asset) {
                [selectAssets addObject:obj.asset];
            }
        }];
        imagePickerController.selectedAssets = selectAssets;
        [self.showView presentViewController:imagePickerController animated:YES completion:nil];
    }];
}

- (void)getImagePickerWithSelectMaxCount:(NSUInteger)maxCount delegate:(id)delegate completion:(void(^)(TZImagePickerController *_Nullable ctl))completion {
    [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Photos completion:^(BOOL granted, BOOL firstTime) {
        if (granted) {
            TZImagePickerController *ctl = [[TZImagePickerController alloc] initForGoChatWithMaxImagesCount:maxCount delegate:delegate];
            ctl.canPlayOrTakeVideoHandler = ^BOOL{
//                BOOL canPlay = ![GCRtcModuleService tipRtcIfHasCall:YES];
//                return canPlay;
                return NO;
            };
            dispatch_main_async_safe(^{
                !completion ?: completion(ctl);
            });
        } else {
            if (!granted && !firstTime) {
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相册。点击“设置”前往系统设置允许%@访问您的相册",@"LeHuan",@"LeHuan"];
                
                [Global_lh_Current_VC.view showmsg:msg];
            }
            dispatch_main_async_safe(^{
                !completion ?: completion(nil);
            });
        }
    }];
}

#pragma mark - TZImagePickerControllerDelegate

- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto {
    [picker dismissViewControllerAnimated:YES completion:nil];
    NSMutableArray *photoItems = [NSMutableArray array];
    [photos enumerateObjectsUsingBlock:^(UIImage*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        GCPhotoListCellItem *item = [GCPhotoListCellItem new];
        item.localImage = obj;
        item.cornerRadius = 6.f;
        if (idx < assets.count) {
            item.asset = assets[idx];
        }
        [photoItems addObject:item];
    }];
    self.selectedPhotos = photoItems;
    self.layout.itemCount = self.selectedPhotos.count;
    [self changeFrame:_selectedPhotos];
    !self.selectPhotosChangeHandler ?: self.selectPhotosChangeHandler(_selectedPhotos.count);
    dispatch_async(dispatch_get_main_queue(), ^{
        //主线程 执行UI
        [self->_collectionV reloadData];
    });
    
    // _collectionView.contentSize = CGSizeMake(0, ((_selectedPhotos.count + 2) / 3 ) * (_margin + _itemWH));
}

// If user picking a video, this callback will be called.
// If system version > iOS8,asset is kind of PHAsset class, else is ALAsset class.
// 如果用户选择了一个视频，下面的handle会被执行
// 如果系统版本大于iOS8，asset是PHAsset类的对象，否则是ALAsset类的对象
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingVideo:(UIImage *)coverImage sourceAssets:(PHAsset *)asset {
    if (asset.duration > 60.5) {
        [Global_lh_Current_VC.view showmsg:@"不可上传超过60s的视频"];
        return;
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
    !self.didPickVideoHandler ?: self.didPickVideoHandler(coverImage, asset);
}

- (void)tz_imagePickerControllerDidCancel:(TZImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark Click Event
- (void)deleteBtnClik:(UIButton *)sender {
    
    
    [_selectedPhotos removeObjectAtIndex:sender.tag];
    _layout.itemCount = _selectedPhotos.count;
    !self.selectPhotosChangeHandler ?: self.selectPhotosChangeHandler(_selectedPhotos.count);
    [self changeFrame:_selectedPhotos];
    
    [_collectionV performBatchUpdates:^{
        NSIndexPath *indexPath = [NSIndexPath indexPathForItem:sender.tag inSection:0];
        [self->_collectionV deleteItemsAtIndexPaths:@[indexPath]];
    } completion:^(BOOL finished) {
        
        
        [self->_collectionV reloadData];
        
    }];
}

- (void)frameChange:(void(^)(CGRect frame))changeBlock {
    self.frameChange = changeBlock;
}

- (void)changeFrame:(NSArray *)photo {
    
    int numOfRow = 0;
    int numOfRowInSec = ((_numOfItemInRow == 0)?4:_numOfItemInRow);
    int numOfPic = (_maxPicNum > photo.count)?(int)(photo.count + 1):(int)photo.count;
    
    numOfRow =  (int)(numOfPic/numOfRowInSec) + (numOfPic%numOfRowInSec?1:0);
    
    _oldFrame = self.frame;
    CGFloat newH = numOfRow*_itemWH + (numOfRow - 1)*_itemMargin + 2*_margin;
    
    //    if (_oldFrame.size.height < newH) {
    _oldFrame.size.height = newH;
    [UIView animateWithDuration:0.3 animations:^{
        
        self.frame = self->_oldFrame;
        self.collectionV.frame = self.bounds;//CGRectMake(0, 0, self.width, self.height);
        [self.collectionV mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(@(self->_oldFrame.size.height));
        }];
    }];
    if(self.frameChange)  self.frameChange(self.frame);
    //    }
    
    
}


@end

