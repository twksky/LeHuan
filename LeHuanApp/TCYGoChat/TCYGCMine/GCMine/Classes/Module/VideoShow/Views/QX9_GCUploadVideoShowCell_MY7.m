//
//  QX9_GCUploadVideoShowCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/5/29.
//

#import "QX9_GCUploadVideoShowCell_MY7.h"
#import "TCYGCMomentModuleService.h"
#import <GCPublic/GCPublic.h>
#import <YYCategories/YYCategoriesMacro.h>
#import "TZImagePickerController.h"
#import <AFBrowser/AFPlayerView.h>
#import "AFBrowserItem.h"

@interface QX9_GCUploadVideoShowCell_MY7 ()<UIImagePickerControllerDelegate,TZImagePickerControllerDelegate>

@property (nonatomic,strong)UIImageView *addImgIcon;
@property (nonatomic,strong)UILabel *desLabel;

@property (nonatomic,assign)GCUploadVideoShowCellType type;
//视频
@property (nonatomic, strong) UIImageView *videoView;

// 自定义封面图片
@property (nonatomic, strong) UIImageView *coverImgView;
@property (nonatomic, strong) QX9_GCReqPublishVideoModelModel_MY7 *model;

@property (nonatomic, strong) UIButton *deleteBtn;

// 审核状态
@property (nonatomic ,strong) UILabel *labelStatus;





@end

@implementation QX9_GCUploadVideoShowCell_MY7

#pragma mark - 构造Cell


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.contentView.backgroundColor = UIColor.whiteColor;
        [self configSubviews];
        
    }
    return self;
}


- (void)configSubviews {
    
    [self.contentView addSubview:self.addImgIcon];
    [self.contentView addSubview:self.desLabel];
    [self.contentView addSubview:self.videoView];
    [self.contentView addSubview:self.coverImgView];
    [self.contentView addSubview:self.labelStatus];
  
    //[self.contentView addSubview:self.deleteBtn];
    
    
    CGFloat top = 10;
    CGFloat width = Screen_W / 3.0f;
    
    [self.addImgIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(top);
        make.left.equalTo(self.contentView.mas_left).offset(20);
        make.height.width.equalTo(@(width));
    }];
    
    [self.videoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.addImgIcon);
    }];
    [self.coverImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.addImgIcon);
    }];

    
//    [self.deleteBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerY.equalTo(self.addImgIcon.mas_top);
//        make.centerX.equalTo(self.addImgIcon.mas_right);
//        make.height.width.equalTo(@(30));
//    }];
//    self.deleteBtn.hidden = YES;
    [self.labelStatus mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.addImgIcon.mas_centerY);
        make.right.equalTo(self.contentView.mas_right).offset(-16);
        make.height.equalTo(@(15));
    }];
    
    [self.desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.addImgIcon.mas_bottom).offset(15);
        make.left.equalTo(self.contentView.mas_left).offset(16);
        make.height.equalTo(@(15));
    }];
}


- (void)configUIShow
{
    if(_type == GCUploadVideoShowCellType_Video){
        self.coverImgView.hidden = YES;
        if(_model.coverImage){
            self.videoView.hidden = NO;
            self.addImgIcon.hidden = YES;
            self.videoView.image = _model.coverImage;
        }else if (_model.videoInfo.videoPic && _model.videoInfo.videoUrl){
            self.videoView.hidden = NO;
            self.addImgIcon.hidden = YES;
        
            self.videoView.image =  [[TZImageManager manager] getImageWithVideoURL:[NSURL URLWithString:_model.videoInfo.videoUrl]];
           // [self.videoView sd_setImageWithURL:[NSURL URLWithString:[_model.videoInfo.videoPic gc_imageUrlWithQuality:100]] placeholderImage:nil completed:nil];
        }else{
            self.videoView.hidden = YES;
            self.addImgIcon.hidden = NO;
        }
        
    }else{
        self.videoView.hidden = YES;
      
        if(_model.customCoverImage){
            self.coverImgView.hidden = NO;
            self.addImgIcon.hidden = YES;
            self.coverImgView.image = _model.customCoverImage;
        }else if (_model.videoInfo.videoPic){
            self.coverImgView.hidden = NO;
            self.addImgIcon.hidden = YES;
            [self.coverImgView sd_setImageWithURL:[NSURL URLWithString:[_model.videoInfo.videoPic gc_imageUrlWithQuality:100]] placeholderImage:nil completed:nil];
        }
        else{
            self.coverImgView.hidden = YES;
            self.addImgIcon.hidden = NO;
        }
    }
}

- (void)reloadCell:(GCUploadVideoShowCellType)type withModel:(QX9_GCReqPublishVideoModelModel_MY7*)model
{
    _type = type;
    _model = model;
    [self configUIShow];
    self.desLabel.text = (_type == GCUploadVideoShowCellType_Video) ? @"上传视频获得曝光和资源位,支持上传5-15秒的视频": @"请露出正脸,美的照片更容易获得曝光";
    
    if(!model.videoInfo.videoPic && !model.videoInfo.videoUrl){
        self.labelStatus.text = @"";
    }else{
        if(model.videoInfo.status == GCVideoShowStatus_Reject){
            self.labelStatus.text = @"审核失败";
        }else if(model.videoInfo.status == GCVideoShowStatus_Review){
            self.labelStatus.text = @"审核中";
        }else{
            self.labelStatus.text = @"审核通过";
        }
    }
    
    
    
  
    
   
    
   

}



+ (CGFloat)height
{
    CGFloat top = 10;
    CGFloat width = Screen_W / 3.0f;
    CGFloat img_des_top = 15;
    
    CGFloat desH = 15;
    CGFloat bottomOffsetY = 20;
    CGFloat height = top + width +img_des_top+desH+bottomOffsetY;
    return height;
}

#pragma mark - getter

- (UIImageView *)addImgIcon
{
    if(!_addImgIcon){
        _addImgIcon = UIImageView.new;
        _addImgIcon.image = [GCMomentModuleService imageNamed:@"moment_icon_photo_add"];
        _addImgIcon.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(addImageAction)];
        [_addImgIcon addGestureRecognizer:tap];
    }
    return _addImgIcon;
}

- (UILabel *)desLabel
{
    if(!_desLabel){
        _desLabel = UILabel.new;
        _desLabel.text = @"上传视频获得曝光和资源位,支持上传5-15秒的视频";
        _desLabel.textColor = GCColor_Text3;
        _desLabel.font = GCFont_Regular(12);
    }
    return _desLabel;
}

- (UIImageView *)videoView {
    if (!_videoView) {
        _videoView = [[UIImageView alloc] init];
        _videoView.userInteractionEnabled = YES;
        UIImageView *indicator = [[UIImageView alloc] initWithImage:[GCMomentModuleService imageNamed:@"moment_icon_video_indicator"]];
        [_videoView addSubview:indicator];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videoTapAction)];
        [_videoView addGestureRecognizer:tapGesture];
        [indicator mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(44, 44));
            make.center.mas_equalTo(0);
        }];
        _videoView.layer.masksToBounds = YES;
        _videoView.layer.cornerRadius = 6.f;
        _videoView.contentMode = UIViewContentModeScaleAspectFill;
        _videoView.clipsToBounds = YES;
    }
    return _videoView;
}


- (UIImageView *)coverImgView
{
    if(!_coverImgView){
        _coverImgView = [[UIImageView alloc] init];
        _coverImgView.layer.cornerRadius = 6.0f;
        _coverImgView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(imgTapAction)];
        [_coverImgView addGestureRecognizer:tapGesture];
        _coverImgView.layer.masksToBounds = YES;
        _coverImgView.clipsToBounds = YES;
        _coverImgView.contentMode = UIViewContentModeScaleAspectFill;
        
    }
    return _coverImgView;
}

- (UIButton *)deleteBtn {
    if (!_deleteBtn) {
        _deleteBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_deleteBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_photo_delete"] forState:UIControlStateNormal];
        [_deleteBtn setImageEdgeInsets:UIEdgeInsetsMake(0, 14, 14, 0)];
        [_deleteBtn addTarget:self action:@selector(deleteAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _deleteBtn;
}

- (UILabel *)labelStatus
{
    if(!_labelStatus){
        _labelStatus = UILabel.new;
        _labelStatus.textAlignment = NSTextAlignmentRight;
        _labelStatus.font = GCFont_Regular(14);
        _labelStatus.textColor = GCColor_Text1;
    }
    return _labelStatus;
}

#pragma mark - actions

- (void)videoTapAction
{
    [self addImageAction];
}

- (void)imgTapAction
{
    [self addImageAction];
}

- (void)addImageAction
{
    @weakify(self);
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        @strongify(self);
        if (!imagePickerController) {
            return;
        }
        
        if(self.type == GCUploadVideoShowCellType_Video){
            imagePickerController.allowPickingImage = NO;
            imagePickerController.allowPickingVideo = YES;
//            imagePickerController.ignorePreViewVideo = YES;
            imagePickerController.videoMaximumDuration = 15;
            imagePickerController.allowPickingMultipleVideo = NO;
            imagePickerController.showSelectedIndex = YES;
            imagePickerController.allowPreview = YES;
            imagePickerController.autoDismiss = NO;
        }else{
            imagePickerController.allowPickingImage = YES;
            imagePickerController.allowPickingVideo = NO;
            imagePickerController.showSelectedIndex = YES;
            imagePickerController.allowPreview = NO;
        }
       // imagePickerController.maxImagesCount = 1;
       
       // imagePickerController.autoDismiss = NO;
       
       
//        imagePickerController.allowTakePicture = YES;
//        imagePickerController.allowPickingVideo = NO;
//        imagePickerController.videoMaximumDuration = 60;
//        imagePickerController.allowPickingMultipleVideo = NO;
//        imagePickerController.autoDismiss = NO;
//        imagePickerController.showSelectedIndex = YES;
//        imagePickerController.ignorePreViewVideo = YES;
//        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
//        imagePickerController.allowPickingVideo = self.selectedPhotos.count == 0;
//        imagePickerController.allowTakeVideo = self.selectedPhotos.count == 0;
//        NSMutableArray *selectAssets = [NSMutableArray array];
//        [self.selectedPhotos enumerateObjectsUsingBlock:^(GCPhotoListCellItem * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//            if (obj.asset) {
//                [selectAssets addObject:obj.asset];
//            }
//        }];
//        imagePickerController.selectedAssets = selectAssets;
        
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        [self.viewController presentViewController:imagePickerController animated:YES completion:nil];
       
    }];
}

- (void)deleteAction
{
    
}

#pragma mark - TZImagePickerControllerDelegate

- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto {
    [picker dismissViewControllerAnimated:YES completion:nil];
    
    
    !self.didPickPhotoHandler ?: self.didPickPhotoHandler(photos.firstObject);
    
//    NSMutableArray *photoItems = [NSMutableArray array];
//    [photos enumerateObjectsUsingBlock:^(UIImage*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//        GCPhotoListCellItem *item = [GCPhotoListCellItem new];
//        item.localImage = obj;
//        item.cornerRadius = 6.f;
//        if (idx < assets.count) {
//            item.asset = assets[idx];
//        }
//        [photoItems addObject:item];
//    }];
//    self.selectedPhotos = photoItems;
//    self.layout.itemCount = self.selectedPhotos.count;
//    [self changeFrame:_selectedPhotos];
//    !self.selectPhotosChangeHandler ?: self.selectPhotosChangeHandler(_selectedPhotos.count);
//    dispatch_async(dispatch_get_main_queue(), ^{
//        //主线程 执行UI
//        [self->_collectionV reloadData];
//    });
    
    // _collectionView.contentSize = CGSizeMake(0, ((_selectedPhotos.count + 2) / 3 ) * (_margin + _itemWH));
    
}

// If user picking a video, this callback will be called.
// If system version > iOS8,asset is kind of PHAsset class, else is ALAsset class.
// 如果用户选择了一个视频，下面的handle会被执行
// 如果系统版本大于iOS8，asset是PHAsset类的对象，否则是ALAsset类的对象
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingVideo:(UIImage *)coverImage sourceAssets:(PHAsset *)asset {
    if (asset.duration > 15.5) {
        MWToast.showMsg(@"最大只能选择15s以内的视频");
        return;
    }
    if (asset.duration < 5) {
        MWToast.showMsg(@"不能选择低于5s内的视频");
        return;
    }
    
    
    [picker dismissViewControllerAnimated:YES completion:nil];
    
   // self.videoView.image = coverImage;
   // self.model.coverImage = coverImage;
    !self.didPickVideoHandler ?: self.didPickVideoHandler(coverImage, asset);
    
    
//    if (asset.duration > 60.5) {
//        MWToast.showMsg(@"不可上传超过60s的视频");
//        return;
//    }
//    [picker dismissViewControllerAnimated:YES completion:nil];
//    !self.didPickVideoHandler ?: self.didPickVideoHandler(coverImage, asset);
}

- (void)tz_imagePickerControllerDidCancel:(TZImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}



@end
