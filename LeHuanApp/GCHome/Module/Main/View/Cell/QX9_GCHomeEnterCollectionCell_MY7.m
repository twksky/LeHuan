//
//  QX9_GCHomeEnterCollectionCell_MY7.m
//  GCHome
//
//  Created by Apple on 2023/12/4.
//

#import "QX9_GCHomeEnterCollectionCell_MY7.h"

#import "GCPublic.h"

@interface QX9_GCHomeEnterCollectionCell_MY7 ()
@property (nonatomic, strong) UIImageView *iconImg;
@property (nonatomic, strong) UIView *visitMeView;

// 提示免费、倒计时

@property (nonatomic, strong)UIView *tipsView;

@property (nonatomic ,strong)GCGlobalConfigIndexItem *configItem;

@end

@implementation QX9_GCHomeEnterCollectionCell_MY7

- (void)dealloc
{
    [self.KVOController unobserveAll];
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

- (void)configSubview
{
    [self.contentView addSubview:self.iconImg];
    [self.iconImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
}

- (UIImageView *)iconImg
{
    if(!_iconImg){
        _iconImg = UIImageView.new;
    }
    return _iconImg;
}



- (UIView *)tipsView
{
    if(!_tipsView){
        _tipsView = UIView.new;
        _tipsView.backgroundColor = Color(@"#ED1265");
        _tipsView.layer.cornerRadius = 8.0f;
        [self.contentView addSubview:_tipsView];
        
        [_tipsView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.iconImg.mas_centerX);
            make.centerY.equalTo(self.iconImg.mas_centerY);
            make.height.equalTo(@(16));
        }];
        
        UILabel *tipsLabel = UILabel.new;
        tipsLabel.textAlignment = NSTextAlignmentCenter;
        tipsLabel.tag = 101;
        tipsLabel.font = Fnt(10);
        tipsLabel.textColor = [UIColor whiteColor];
        [_tipsView addSubview:tipsLabel];
        [tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(8);
            make.right.offset(-8);
            make.height.equalTo(@(16));
        }];
    }
    return _tipsView;
}


-(void)updateWithModel:(GCGlobalConfigIndexItem *)model
{
   
    _configItem = model;
    
    NSString *imgName = nil;
    switch (model.itemId) {
        case GCHomeHeaderEnterTypeVideo:
            imgName = @"home_header_video";
            break;
        case GCHomeHeaderEnterTypeVoice:
            imgName = @"home_header_voice";
            break;
        case GCHomeHeaderEnterTypeShare:
            imgName = @"home_header_share";
            break;
        case GCHomeHeaderEnterTypeVisiteMe:
            imgName = @"home_header_visit2";
            break;
        case GCHomeHeaderEnterTypeFreeChat:
            imgName = @"home_header_freechat";
            break;
        case GCHomeHeaderEnterTypeTask:
            imgName = @"home_header_task";
            break;
        case GCHomeHeaderEnterActiveData:
            imgName = @"home_header_active_data";
            break;
        case GCHomeHeaderEnterIncomeData:
            imgName = @"home_header_income";
            break;
        default:
            imgName = @"";
            break;
    }
    self.iconImg.image = [UIImage imageNamed:imgName];
    
    [self addKVO];
    [self updateTipsView];
}



- (void)updateVisiteView:(NSArray *)array
{
    if(array.count >= 3){
        self.iconImg.image = [UIImage imageNamed:@"home_header_visit"];
        [self visitMeView];
        
        UIImageView *centerView = [self.visitMeView viewWithTag:100];
        
        UIImageView *leftImgV = [self.visitMeView viewWithTag:101];
        UIImageView *rightImgV = [self.visitMeView viewWithTag:102];
        
        [centerView sd_setImageWithURL:[NSURL URLWithString:[array.firstObject gc_imageUrlWithQuality:40]]];
        [leftImgV sd_setImageWithURL:[NSURL URLWithString:[array[1] gc_imageUrlWithQuality:40]]];
        [rightImgV sd_setImageWithURL:[NSURL URLWithString:[array[2] gc_imageUrlWithQuality:40]]];
        
    }else{
        MWRemoveView(_visitMeView);
        self.iconImg.image = [UIImage imageNamed:@"home_header_visit2"];
    }
}



- (void)updateTipsView
{
    if (self.configItem.itemId == GCHomeHeaderEnterTypeVideo ||
        self.configItem.itemId == GCHomeHeaderEnterTypeVoice ||
        self.configItem.itemId == GCHomeHeaderEnterTypeFreeChat) {
        
        if(self.configItem.customDiaplayName && self.configItem.customDiaplayName.length >0){
            [self tipsView];
            UILabel *tipsLabel = [self.tipsView viewWithTag:101];
            tipsLabel.text = self.configItem.customDiaplayName;
        }else{
            if(_tipsView) MWRemoveView(_tipsView);
        }
    }else{
        if(_tipsView) MWRemoveView(_tipsView);
    }
}


/// 添加KVO监听
- (void)addKVO {
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    
    [self.KVOController observe:self.configItem keyPath:MWProperty(self.configItem, customDiaplayName) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        dispatch_main_async_safe(^{
            [weakSelf updateTipsView];
        });
    }];
    
}


#pragma mark - getter

- (UIView *)visitMeView
{
    if(!_visitMeView){
        _visitMeView = UIView.new;
        _visitMeView.backgroundColor = [UIColor clearColor];
        CGFloat smallW = 23;
        CGFloat bigW = 28;
        UIImageView *iconImgLeft = [self commonImgView];
        iconImgLeft.layer.cornerRadius = smallW/2.0f;
        iconImgLeft.tag = 101;
        UIImageView *iconImgRight = [self commonImgView];
        iconImgRight.tag = 102;
        iconImgRight.layer.cornerRadius = smallW/2.0f;
        UIImageView *centerView = [self commonImgView];
        centerView.tag = 100;
        centerView.layer.cornerRadius = bigW/2.0f;
        
        
        
        [_visitMeView addSubview:iconImgLeft];
        [_visitMeView addSubview:iconImgRight];
        [_visitMeView addSubview:centerView];
        
        [centerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_visitMeView.mas_centerY);
            make.centerX.equalTo(_visitMeView.mas_centerX);
            make.width.height.equalTo(@(bigW));
        }];
        
        [iconImgLeft mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(centerView.mas_centerY);
            make.right.equalTo(_visitMeView.mas_centerX).offset(-2);
            make.width.height.equalTo(@(smallW));
        }];
        
        [iconImgRight mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(centerView.mas_centerY);
            make.left.equalTo(_visitMeView.mas_centerX).offset(2);
            make.width.height.equalTo(@(smallW));
        }];
        
        [self.iconImg addSubview:_visitMeView];
        
        [_visitMeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.iconImg.mas_top).offset(14);
            make.left.equalTo(self.iconImg.mas_left);
            make.right.equalTo(self.iconImg.mas_right);
            make.height.equalTo(@(bigW));
        }];
        
    }
    return _visitMeView;
}


- (UIImageView *)commonImgView
{
    UIImageView *imgV = UIImageView.new;
   // imgV.backgroundColor = [UIColor redColor];
    imgV.clipsToBounds = YES;
    imgV.layer.borderColor = UIColor.whiteColor.CGColor;
    imgV.layer.borderWidth = 1.0f;
    return imgV;
}






@end
