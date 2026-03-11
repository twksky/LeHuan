//
//  GCAccostViewController.m
//  AFBrowser
//
//  Created by pst on 2022/5/11.
//

#import "TCYGCAccostViewController.h"
//#import "TCYGCAccostTableViewCell.h"
#import "QX9_GCAccostWordEditViewController_MY7.h"
#import "QX9_GCAccostVoiceEditViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCAccostListModel.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCAccostImageEditViewController_MY7.h"
#import "QX9_GCAccostImageCell_MY7.h"
#import "QX9_GCAccostTextCell_MY7.h"
#import "QX9_GCAccostVoiceCell_MY7.h"
#import "TZImagePickerController.h"
#import "AttributedStringCommon.h"

@interface TCYGCAccostViewController ()<MWPageStateDelegate,TZImagePickerControllerDelegate>
/* dataArr */
@property(nonatomic,strong)NSMutableArray<NSMutableArray<GCAccostItemModel *> *> *dataArr;
@property (nonatomic, strong)GCAccostItemModel *picItemModel;

@property (nonatomic, strong)UIImageView *bgImgV;
@end

@implementation TCYGCAccostViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubview];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self requestAccostList];// 请求搭讪语列表
}

- (void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [MWAudioPlayer stop];
}

#pragma mark - UI

-(void)configSubview{
    self.view.backgroundColor = UIColor.whiteColor;
    [self initNavigationItemWithTitle:@"自定义搭讪语" backgroundColor:[UIColor clearColor] showLine:YES];
    
    [self setupTableview];
    
    [self bgImgV];
    
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(requestAccostList) name:@"GCAccostViewController_requestAccostList" object:nil];
}

// 配置tableview
-(void)setupTableview{
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.view);
        make.top.mas_equalTo(NaviBar_H);
    }];
    self.tableView.backgroundColor = [UIColor clearColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.pageStateDelegate = self;
    self.tableView.updatePageStateWhenReload = YES;
    
    [self.tableView registerClass:QX9_GCAccostTextCell_MY7.class  forCellReuseIdentifier:NSStringFromClass(QX9_GCAccostTextCell_MY7.class)];
    
    [self.tableView registerClass:QX9_GCAccostImageCell_MY7.class  forCellReuseIdentifier:NSStringFromClass(QX9_GCAccostImageCell_MY7.class)];

    //self.tableView.sectionHeaderHeight = 10;
    
    
    [self.tableView registerClass:QX9_GCAccostVoiceCell_MY7.class  forCellReuseIdentifier:NSStringFromClass(QX9_GCAccostVoiceCell_MY7.class)];
    
    
    [self.tableView registerClass:UITableViewCell.class  forCellReuseIdentifier:NSStringFromClass(UITableViewCell.class)];
}


- (UIImageView *)bgImgV
{
    if (!_bgImgV) {
        _bgImgV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 256)];
        _bgImgV.image = [GCHomeModuleService imageNamed:@"home_bg"];

        [self.view insertSubview:_bgImgV atIndex:0];
        
    }
    return _bgImgV;
}

#pragma mark - lazy
-(NSMutableArray<NSMutableArray<GCAccostItemModel *> *> *)dataArr{
    if (!_dataArr) {
        _dataArr = [NSMutableArray new];
    }
    return _dataArr;
}

#pragma mark -TableView DataSource Delegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    

    
    NSMutableArray<GCAccostItemModel *> *modelarr = self.dataArr[indexPath.row];
    
    switch (self.dataArr[indexPath.row].firstObject.type) {
        case GCAccostTypeWord:
        {
            QX9_GCAccostTextCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAccostTextCell_MY7.class) forIndexPath:indexPath];
            [cell updateCellWithModelArr:modelarr];
            
            return cell;
        }
            break;
            
        case GCAccostTypeVoice:{
            QX9_GCAccostVoiceCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAccostVoiceCell_MY7.class) forIndexPath:indexPath];
            [cell updateCellWithModelArr:modelarr];
            return cell;
        }
            break;
            
        case GCAccostTypePicture:{
            QX9_GCAccostImageCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAccostImageCell_MY7.class) forIndexPath:indexPath];
            [cell updateCellWithModelArr:modelarr];
            return cell;
        }
            break;
        default:
        {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAccostTextCell_MY7.class) forIndexPath:indexPath];
            
            return cell;
        }
            break;
    }
    
    
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
//    GCAccostItemModel *model = self.dataArr[indexPath.row];
//    [self didCellActionWithModel:model];
}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return [self cellHeight:self.dataArr[indexPath.row]] ;
}

- (CGFloat)cellHeight:(NSMutableArray <GCAccostItemModel *> *)arr
{
    if (arr.firstObject.type == GCAccostTypeVoice ) {
        return 45*arr.count+100+5;
    }else if(arr.firstObject.type == GCAccostTypePicture){
        return 90*arr.count+80+5;
    }
    else if(arr.firstObject.type == GCAccostTypeWord){
        
        NSInteger cH  = 40 + 40;
        
        for (GCAccostItemModel *model in arr) {
            
            CGFloat maxTextWidth = Screen_W /2.0f;
            
            if (model.content.length <= 0) {
                model.wordSize = CGSizeMake(0, 36+5);
            }else{
                CGSize size = [AttributedStringCommon sizeWithText:model.content font:GCFont(12) maxSize:CGSizeMake(maxTextWidth, CGFLOAT_MAX)];
                CGFloat textWidth = size.width +2;
                CGFloat textH = 36;
                if (size.height > textH) {
                    textH = size.height+2;
                }
                model.wordSize = CGSizeMake(textWidth, textH);
            }
            
            // CGFloat offsetY = 12;
            
            
            // CGFloat topY = 10;
            //CGFloat titleH = 20;
            
            //CGFloat title_cor_Y = 10;
            
            cH = model.wordSize.height+5 + cH;
        }
        
        return cH;
        
    }
    
    
    return 90;
}

/*
-(CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 60;
}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}*/


#pragma mark - MWPageStateDelegate 无网络/空页面点击代理

- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            [self requestAccostList];
            break;
            
        default:
            break;
    }
}

/// 配置状态样式
- (void)pageStateMaker:(MWPageStateMaker *)make willSetPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            make.backgroundColor(UIColor.whiteColor);
            break;
            
        default:
            break;
    }
}

#pragma mark - 点击cell中的气泡背景 GCAccostTableViewCellDelegate
-(void)didTipBgViewActionWithModel:(GCAccostItemModel *)model{
    // 审核中,不需要交互
    if (model.status == GCAccostStatuTypeIng) {
        return;
    }
    [self didCellActionWithModel:model];
}

#pragma mark - event

// 点击cell数据判断
-(void)didCellActionWithModel:(GCAccostItemModel*)model{
    switch (model.type) {
            // 文本
        case GCAccostTypeWord:
        {
            // 审核中
            if (model.status == GCAccostStatuTypeIng) {
                MWToast.showMsg(@"自定义搭讪语正在审核中");
                return;
            }
            if (model.content.length) {
                WeakSelf(self);
                [MWAlerter alertSheetTitle:@"文字搭讪" items:@[@"编辑",@"删除"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                    // 编辑
                    StrongSelf(self);
                    if (index == 0) {
                        [self jumpAccostWordWithModel:model];
                    }
                    // 删除
                    else if (index == 1){
                        [self requestUpdateAccostWithModel:model];
                    }
                    
                }];
            }
            else{
                // 编辑页
                [self jumpAccostWordWithModel:model];
            }
        }
            break;
            // 语音
        case GCAccostTypeVoice:
        {
            // 审核中
            if (model.status == GCAccostStatuTypeIng) {
                MWToast.showMsg(@"自定义搭讪语正在审核中");
                return;
            }
            if (model.content.length) {
                WeakSelf(self);
                [MWAlerter alertSheetTitle:@"语音搭讪" items:@[@"重新录制",@"删除"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                    // 重新录制
                    StrongSelf(self);
                    // 停止播放
                    [MWAudioPlayer stop];
                    if (index == 0) {
                        [self jumpAccostVoiceWithModel:model];
                    }
                    // 删除
                    else if (index == 1){
                        [self requestUpdateAccostWithModel:model];
                    }
                    
                }];
            }
            else{
                // 编辑页
                [self jumpAccostVoiceWithModel:model];
            }
        }
            break;
            
        // 图片
            
        case GCAccostTypePicture:
        {
            // 审核中
            if (model.status == GCAccostStatuTypeIng) {
                MWToast.showMsg(@"自定义搭讪图片正在审核中");
                return;
            }
            
            
            if(model.content.length){
                WeakSelf(self);
                [MWAlerter alertSheetTitle:@"图片搭讪" items:@[@"编辑",@"删除"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                    // 编辑
                    StrongSelf(self);
                    if (index == 0) {
                       // [self jumpAccostWordWithModel:model];
                       // [self jumpAccostImageWithModel:model];
//                        [self selectImageTap];
                    }
                    // 删除
                    else if (index == 1){
                        [self requestUpdateAccostWithModel:model];
                    }
                    
                }];
                
                return;
            }
            
            //编辑页面
//            [self selectImageTap];
           // [self jumpAccostImageWithModel:model];
            
        }
            break;
        default:
            break;
    }
}

// 跳转搭讪语文本编辑
-(void)jumpAccostWordWithModel:(GCAccostItemModel *)model{
    QX9_GCAccostWordEditViewController_MY7 *vc = QX9_GCAccostWordEditViewController_MY7.new;
    vc.model = model;
    [self.navigationController pushViewController:vc animated:YES];
}

// 跳转搭讪语语音编辑
-(void)jumpAccostVoiceWithModel:(GCAccostItemModel *)model{
    QX9_GCAccostVoiceEditViewController_MY7 *vc = QX9_GCAccostVoiceEditViewController_MY7.new;
    vc.model = model;
    [self.navigationController pushViewController:vc animated:YES];
}

// 跳转图片编辑
-(void)jumpAccostImageWithModel:(GCAccostItemModel *)model{
    QX9_GCAccostImageEditViewController_MY7 *vc = QX9_GCAccostImageEditViewController_MY7.new;
    vc.model = model;
    [self.navigationController pushViewController:vc animated:YES];
}



// 重构数据
-(void)resetDataWithListModel:(GCAccostListModel *)listModel{
    // 先清空原有数据
    [self.dataArr removeAllObjects];
    // 文本
    GCAccostItemModel *orignWordModel = GCAccostItemModel.new;
    orignWordModel.type = GCAccostTypeWord;
    orignWordModel.content = nil;
    orignWordModel.duration = 0;
    orignWordModel.status = GCAccostStatuTypeNone;
    [self.dataArr addObject:[NSMutableArray arrayWithObject:orignWordModel]];
    // 语音
    GCAccostItemModel *orignVoiceModel = GCAccostItemModel.new;
    orignVoiceModel.type = GCAccostTypeVoice;
    orignVoiceModel.content = nil;
    orignVoiceModel.duration = 0;
    orignVoiceModel.status = GCAccostStatuTypeNone;
    [self.dataArr addObject:[NSMutableArray arrayWithObject:orignVoiceModel]];
    
    // 图片
    GCAccostItemModel *orignImageModel = GCAccostItemModel.new;
    orignImageModel.type = GCAccostTypePicture;
    orignImageModel.content = nil;
    orignImageModel.duration = 0;
    orignImageModel.status = GCAccostStatuTypeNone;
    [self.dataArr addObject:[NSMutableArray arrayWithObject:orignImageModel]];
//    _picItemModel = orignWordModel;
    
    
    NSMutableArray<GCAccostItemModel *> *wordModelArr = [NSMutableArray array];
    NSMutableArray<GCAccostItemModel *> *voiceModelArr = [NSMutableArray array];
    NSMutableArray<GCAccostItemModel *> *imageModelArr = [NSMutableArray array];
    for (GCAccostItemModel *model in listModel.pickup) {
        // 目前搭讪语只支持： 文本 和 语音
        if (model.type == GCAccostTypeWord) {
//            wordModel = model;
            [wordModelArr addObject:model];
        }
        if (model.type == GCAccostTypeVoice) {
//            voiceModel = model;
            [voiceModelArr addObject:model];
        }
        if(model.type == GCAccostTypePicture){
//            imageModel = model;
            [imageModelArr addObject:model];
        }
    }
    // 文本
    if (self.dataArr.count > 0 && wordModelArr.count != 0) {
        [self.dataArr replaceObjectAtIndex:0 withObject:wordModelArr];
    }
    // 语音
    if (self.dataArr.count > 1 && voiceModelArr.count != 0) {
        [self.dataArr replaceObjectAtIndex:1 withObject:voiceModelArr];
    }
    //图片
    if (self.dataArr.count > 2 && imageModelArr.count != 0) {
        [self.dataArr replaceObjectAtIndex:2 withObject:imageModelArr];
        
//        _picItemModel = imageModel;
    }
    
}

#pragma mark - 接口

// 请求搭讪语列表
-(void)requestAccostList{
    //GCAccostListModel
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:GCAccostListModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCAccostListModel *listModel = response.data;
            // 1、重构数据
            [self resetDataWithListModel:listModel];
        }
        [self.tableView reloadData];
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataArr.count userInfo:nil];
    }]getAccostList];
}

// 删除搭讪语
-(void)requestUpdateAccostWithModel:(GCAccostItemModel *)model{
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            // 请求列表数据，刷新
            [self requestAccostList];
        }
    }]updateAccostWithOperateType:GCOperateTypeDelete accostType:model.type content:model.content rid:model.rId duration:model.duration];
}

#pragma mark - 图片选择和上传处理

- (void)selectImageTap
{
    WeakSelf(self);
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.maxImagesCount = 1;
        imagePickerController.allowPreview = NO;
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        imagePickerController.didFinishPickingPhotosHandle = ^(NSArray<UIImage *> *photos, NSArray *assets, BOOL isSelectOriginalPhoto) {
            if (photos.count > 0) {
                //[weakself uploadImage:photos[0]];
                //weakself.hasSelectImage = YES;
                //weakself.aImage =  photos.firstObject;
               // weakself.selectImageView.image = weakself.aImage;
                weakself.picItemModel.contentImage = photos.firstObject;
                [weakself.tableView reloadData];
                [weakself requestUploadImageWithFileData];
                
            }
        };
        [self presentViewController:imagePickerController animated:YES completion:nil];
    }];
}

// 上传图片文件
-(void)requestUploadImageWithFileData {
    
    WeakSelf(self);
    [[self.api makeHudOption:MWProgressHudOptionAll] uploadAccostImage:self.picItemModel.contentImage progress:^(float progress) {
    } completion:^(NSString *url) {
        StrongSelf(self);
        
        [self requestUploadAccostImageWithUrl:url];
    }];
}
// 更新图片搭讪语
-(void)requestUploadAccostImageWithUrl:(NSString *)imageUrl {
    WeakSelf(self);
    
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
           // [self.navigationController popViewControllerAnimated:YES];
            MWToast.priority(MWToastPriorityConcurrence).showMsg(@"自定义搭讪图片已上传，等待审核中");
        }
    }]updateAccostWithOperateType:self.picItemModel.content.length ? GCOperateTypeUpdate : GCOperateTypeInsert accostType:GCAccostTypePicture content:imageUrl rid:0 duration:0];
}

@end
