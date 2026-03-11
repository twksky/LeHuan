//
//  HXCollectionView.m
//  CutName
//
//  Created by Guohx on 16/6/30.
//  Copyright © 2016年 howsur. All rights reserved.
//

#import "HXCollectionView.h"

#import "TZImagePickerController.h"
#import <GCPublic/QX9_GCPhotoItemCell_MY7.h>
#import <GCPublic/LxGridViewFlowLayout.h>

#import <Masonry/Masonry.h>

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
 


@interface HXCollectionView()<TZImagePickerControllerDelegate,UICollectionViewDataSource,UICollectionViewDelegate,UIActionSheetDelegate,UIImagePickerControllerDelegate,UIAlertViewDelegate,UINavigationControllerDelegate,UIGestureRecognizerDelegate> {
    
    
}
@property (nonatomic, strong) UICollectionView * collectionV;

@property (nonatomic, copy) void(^frameChange)(CGRect frame);

@property (nonatomic,assign) CGFloat  itemWH;
@property (nonatomic,strong) LxGridViewFlowLayout * layout;

@property (nonatomic, assign) CGRect oldFrame;

@property (nonatomic, copy) void(^selImgBlk)(UIImage * img);

@end


@implementation HXCollectionView

#pragma mark- public
/// 添加图片
/// @param photo 图片模型
- (void)addImgItem:(QX9_GCAlbumPhotoModel_MY7 *)photo {
    if (self.selectedPhotos.count) {
        [self.selectedPhotos insertObject:photo atIndex:0];
    } else {
        [self.selectedPhotos addObject:photo];
    }
    [self.collectionV reloadData];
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

- (void)setAddBtnShowFirst:(BOOL)addBtnShowFirst {
    _addBtnShowFirst = addBtnShowFirst;
    _layout.lockFirstItem = addBtnShowFirst;
}

/// 新的索引
/// @param indexPath 索引
- (NSIndexPath *)getCurrIndex:(NSIndexPath *)indexPath {
    NSIndexPath * newIndexPath = [NSIndexPath indexPathForRow:indexPath.row inSection:indexPath.section];
    if (self.addBtnShowFirst) {
        newIndexPath = [NSIndexPath indexPathForRow:indexPath.row - 1 inSection:indexPath.section];
        return newIndexPath;
    }
    return newIndexPath;
}

- (void)setSelectedPhotos:(NSMutableArray *)selectedPhotos {
    
}

#pragma mark- #############照片多选############
- (void)collectionInit {
    
    self.maxPicHiddenAddBtn = YES;
    self.addBtnShowFirst = NO;
    
    _selectedPhotos = [NSMutableArray array];
    [self layoutUpdate];
    
    _collectionV = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, self.frame.size.width, self.frame.size.height) collectionViewLayout:_layout];
    //    CGFloat rgb = 244 / 255.0;
    _collectionV.alwaysBounceVertical = YES;
    _collectionV.backgroundColor = [UIColor clearColor];//[UIColor colorWithRed:rgb green:rgb blue:rgb alpha:1.0];

    _collectionV.dataSource = self;
    _collectionV.delegate = self;
    _collectionV.scrollEnabled = YES;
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
}

#pragma mark UICollectionView

- (NSInteger)collectionView:(HXCollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    
    return _selectedPhotos.count + 1;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCPhotoItemCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"TZTestCell" forIndexPath:indexPath];
    cell.videoImageView.hidden = YES;
    
    if (self.addBtnShowFirst) {
        NSIndexPath * newIndexPath = [self getCurrIndex:indexPath];
        if (indexPath.row == 0) {
            [cell.imageView sd_setImageWithURL:nil placeholderImage:nil];
            cell.imageView.image = [GCModuleService imageNamed:@"icon_addImg"];
            cell.imageView.contentMode = UIViewContentModeScaleAspectFit;
            cell.deleteBtn.hidden = YES;
            cell.statusLb.hidden = YES;
            cell.failLb.hidden = YES;
        } else {
            cell.imageView.image = nil;
            QX9_GCAlbumPhotoModel_MY7 * photo = _selectedPhotos[newIndexPath.row];
            
            [cell.imageView sd_setImageWithURL:[NSURL URLWithString:photo.src] placeholderImage:PlaceholderImage_Default];
            
            cell.imageView.contentMode = UIViewContentModeScaleAspectFill;
            
            cell.deleteBtn.hidden = self.needShowDeleteBtn?NO:YES;
            cell.statusLb.hidden = photo.status == 0 ? NO : YES;
            cell.failLb.hidden = photo.status == 2 ? NO : YES;
        }
        
//        if (self.maxPicHiddenAddBtn) {
//            //最大可选 == 选择数,隐藏添加按钮
//            if (self.maxPicNum == self.selectedPhotos.count && indexPath.row == _selectedPhotos.count) {
//                cell.hidden = YES;
//            } else {
//                cell.hidden = NO;
//            }
//        }
        
        cell.deleteBtn.tag = newIndexPath.row;
        [cell.deleteBtn addTarget:self action:@selector(deleteBtnClik:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
        
    } else {
        
        if (indexPath.row == _selectedPhotos.count) {
            
            cell.imageView.image = [GCModuleService imageNamed:@"icon_addImg"];
            cell.imageView.contentMode = UIViewContentModeScaleAspectFit;
            cell.deleteBtn.hidden = YES;
            cell.statusLb.hidden = YES;
            cell.failLb.hidden = YES;
        } else {
            cell.imageView.image = _selectedPhotos[indexPath.row];
            cell.imageView.contentMode = UIViewContentModeScaleAspectFill;
            cell.statusLb.hidden = YES;
            cell.failLb.hidden = YES;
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
    
   
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSLog(@"++++++++collectionView+++++++++++++++++");
    BOOL isAddBtn = self.addBtnShowFirst?(indexPath.row == 0):(indexPath.row == _selectedPhotos.count);
    if (isAddBtn) {
        !self.callAlbumBlk?:self.callAlbumBlk();
    } else { // preview photos or video / 预览照片或者视频
        NSIndexPath * newIndexPath = [self getCurrIndex:indexPath];
        QX9_GCAlbumPhotoModel_MY7 * photo = _selectedPhotos[newIndexPath.row];
        !self.itemClickBlk?:self.itemClickBlk(photo,newIndexPath.row,self.selectedPhotos);
        
        /*
        if(!self.itemClickBlk){
            QX9_GCPhotoItemCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"TZTestCell" forIndexPath:indexPath];
            !self.newItemClickBlk?:self.newItemClickBlk(cell.imageView, photo, newIndexPath.row, self.selectedPhotos);
        }*/
    }
}

- (void)collectionView:(UICollectionView *)collectionView itemAtIndexPath:(NSIndexPath *)sourceIndexPath didMoveToIndexPath:(NSIndexPath *)destinationIndexPath {
    
    //移动过程
    
}

- (void)collectionView:(UICollectionView *)collectionView itemAtIndexPath:(NSIndexPath *)sourceIndexPath endMoveToIndexPath:(NSIndexPath *)destinationIndexPath {
    
    NSIndexPath * newSourceIndexPath = [self getCurrIndex:sourceIndexPath];
    NSIndexPath * newDestinationIndexPath = [self getCurrIndex:destinationIndexPath];
    
    if (self.addBtnShowFirst) {
        if (sourceIndexPath.item == 0 || destinationIndexPath.item == 0) return;
    } else {
        if (sourceIndexPath.item >= _selectedPhotos.count || destinationIndexPath.item >= _selectedPhotos.count) return;
    }
    
    id item = _selectedPhotos[newSourceIndexPath.item];
    if (item) {
        
        void(^updateUIBlk)(void);
        updateUIBlk = ^{

          id objectPhoto =  [self.selectedPhotos objectAtIndex:newSourceIndexPath.row];
          [self.selectedPhotos removeObjectAtIndex:newSourceIndexPath.row];
          [self.selectedPhotos insertObject:objectPhoto atIndex:newDestinationIndexPath.row];
          
          [collectionView reloadData];
      };
        QX9_GCAlbumPhotoModel_MY7 * sourceItem = self.selectedPhotos[newSourceIndexPath.row];
        !self.exchangeCellBlk?:self.exchangeCellBlk(sourceItem,newDestinationIndexPath,updateUIBlk);

    }
}

- (void)collectionView:(HXCollectionView *)collectionView willDisplayCell:(UICollectionViewCell *)cell forItemAtIndexPath:(NSIndexPath *)indexPath
{

}

- (BOOL)collectionView:(UICollectionView *)collectionView canMoveItemAtIndexPath:(NSIndexPath *)indexPath {
    
    if (self.addBtnShowFirst && indexPath.row == 0) {
        return NO;
    } else if (!self.addBtnShowFirst && indexPath.row == self.selectedPhotos.count) {
        return NO;
    }
     return YES;
}

#pragma mark - TZImagePickerController

/// 选择图片
/// @param handle 回调
- (void)pushImagePickerControllerWithHandle:(void(^)(UIImage * img))handle {
    self.selImgBlk = handle;
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowTakePicture = YES;
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.maxImagesCount = 1;
        imagePickerController.videoMaximumDuration = 60;
        imagePickerController.allowPickingMultipleVideo = NO;
        
        imagePickerController.allowCrop = YES;
        imagePickerController.cropRect = CGRectMake(0, (Screen_H - Screen_W)/2, Screen_W, Screen_W);
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        [self.showView presentViewController:imagePickerController animated:YES completion:nil];
    }];
}

#pragma mark - TZImagePickerControllerDelegate

- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto {
//    [_selectedPhotos removeAllObjects];
//    [_selectedPhotos addObjectsFromArray:photos];
//    _layout.itemCount = _selectedPhotos.count;
    
    !self.selImgBlk?:self.selImgBlk([photos firstObject]);
    
    [self changeFrame:_selectedPhotos];
    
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
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingVideo:(UIImage *)coverImage sourceAssets:(id)asset {
    [_selectedPhotos addObjectsFromArray:@[coverImage]];

    _layout.itemCount = _selectedPhotos.count;
   
    [_collectionV reloadData];
}


#pragma mark Click Event
- (void)deleteBtnClik:(UIButton *)sender {
    
    
    [_selectedPhotos removeObjectAtIndex:sender.tag];
    _layout.itemCount = _selectedPhotos.count;

    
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
    
    return;
    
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

