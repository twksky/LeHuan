//
//  GCHistoryNobleView.m
//  AFBrowser
//
//  Created by pst on 2022/2/23.
//

#import "QX9_GCHistoryNobleView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/NSAttributedString+Extension.h>

@interface QX9_GCHistoryNobleView_MY7 ()
/** 访客头像背景图 */
@property (nonatomic, strong) UIView *visitUserBgView;
/** 访问人数 */
@property (nonatomic, strong) UILabel *visitLab;
/** 贵族 */
@property (nonatomic, strong) UILabel *nobleLab;
/** 开通贵族 */
@property (nonatomic, strong) UIButton *openNobleBtn;
@end

@implementation QX9_GCHistoryNobleView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}
#pragma mark -- data
-(void)setListModel:(QX9_GCHistoryListModel_MY7 *)listModel{
    _listModel = listModel;
    // 头像
    for (UIView *subView in self.visitUserBgView.subviews) {
        [subView removeFromSuperview];
    }
    NSMutableArray *headerArr = [NSMutableArray array];
    int i = 0;
    for (QX9_GCHistoryListItemModel_MY7 *model in listModel.items) {
        if (i < 4) {
            [headerArr addObject:model];
            i ++;
        }
        else{
            break;
        }
    }
    if (headerArr.count > 0) {
        CGFloat orginX = (Screen_W - headerArr.count * 70 - (headerArr.count - 1) * 10)/2.0;
        for (int i = 0; i < headerArr.count; i ++) {
            QX9_GCHistoryListItemModel_MY7 *model = headerArr[i];
            NSString *imgUrl = model.user.avatar;
            UIImageView *userImg = [[UIImageView alloc] initWithFrame:CGRectMake(orginX + i * (70 + 10) , 0, 70, 78)];
            [userImg sd_setImageWithURL:[NSURL URLWithString:[imgUrl gc_imageUrlWithQuality:20]] placeholderImage:nil completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            }];
            userImg.contentMode = UIViewContentModeScaleAspectFill;
            GCViewRadius(userImg, 10);
            [self.visitUserBgView addSubview:userImg];
            // 毛玻璃
            UIVisualEffectView *effectView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:4]];
            effectView.frame = userImg.bounds;
            [userImg addSubview:effectView];
            
            //创建需要的毛玻璃特效类型
//            UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
//            //毛玻璃view 视图
//            UIVisualEffectView *effectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
//            //添加到要有毛玻璃特效的控件中
//            effectView.frame = userImg.bounds;
//            //设置模糊透明度
//            effectView.contentMode = UIViewContentModeScaleAspectFill;
//            effectView.alpha = 0.9f;
//            [userImg addSubview:effectView];
        }
    }
    // 访客人数
    NSString *visitNum = [NSString getNumWithNum:listModel.total];
    NSString *content = [NSString stringWithFormat:@"哇，有 %@ 人默默关注我，对我感兴趣！", visitNum];
    NSRange grayRange = NSMakeRange([content rangeOfString:visitNum].location, [content rangeOfString:visitNum].length);
    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:content];
    attr.yy_lineHeightMultiple = 1.12;
    [attr yy_setColor:GCColor_Main range:grayRange];
    self.visitLab.attributedText = attr;
    self.visitLab.textAlignment = NSTextAlignmentCenter;
    // 开通贵族
    NSString *nobleStr = @"「VIP」";
    NSString *nobleFullStr = @"开通「VIP」查看所有访客记录";
    NSRange nobelRange = NSMakeRange([nobleFullStr rangeOfString:nobleStr].location, [nobleFullStr rangeOfString:nobleStr].length);
    NSMutableAttributedString *nobleAttr = [[NSMutableAttributedString alloc] initWithString:nobleFullStr];
    nobleAttr.yy_lineHeightMultiple = 0.98;
    [nobleAttr yy_setColor:GCColor_Main range:nobelRange];
    self.nobleLab.attributedText = nobleAttr;
    self.nobleLab.textAlignment = NSTextAlignmentCenter;
}

#pragma mark -- UI

-(void)configSubviews{
    [self visitUserBgView];
    [self visitLab];
    [self nobleLab];
    [self openNobleBtn];
    
    
    // 访客人数
    NSString *visitNum = [NSString getNumWithNum:0];
    NSString *content = [NSString stringWithFormat:@"哇，有 %@ 人默默关注我，对我感兴趣！", visitNum];
    NSRange grayRange = NSMakeRange([content rangeOfString:visitNum].location, [content rangeOfString:visitNum].length);
    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:content];
    attr.yy_lineHeightMultiple = 1.12;
    [attr yy_setColor:GCColor_Main range:grayRange];
    self.visitLab.attributedText = attr;
    self.visitLab.textAlignment = NSTextAlignmentCenter;
    // 开通贵族
    NSString *nobleStr = @"「贵族」";
    NSString *nobleFullStr = @"开通「贵族」查看所有访客记录";
    NSRange nobelRange = NSMakeRange([nobleFullStr rangeOfString:nobleStr].location, [nobleFullStr rangeOfString:nobleStr].length);
    NSMutableAttributedString *nobleAttr = [[NSMutableAttributedString alloc] initWithString:nobleFullStr];
    nobleAttr.yy_lineHeightMultiple = 0.98;
    [nobleAttr yy_setColor:GCColor_Main range:nobelRange];
    self.nobleLab.attributedText = nobleAttr;
    self.nobleLab.textAlignment = NSTextAlignmentCenter;
}
/** visitUserBgView */
- (UIView *)visitUserBgView{
    if (!_visitUserBgView) {
        _visitUserBgView = [UIView new];
        [self addSubview:_visitUserBgView];
        [_visitUserBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(self);
            make.height.mas_equalTo(78);
            make.top.mas_equalTo(163);
        }];
    }
    return _visitUserBgView;
}
/** visitLab */
-(UILabel *)visitLab{
    if (!_visitLab) {
        _visitLab = [UILabel new];
        _visitLab.font = GCFont_Regular(14);
        _visitLab.textColor = GCColor_Text4;
        _visitLab.textAlignment = 1;
        [self addSubview:_visitLab];
        [_visitLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(self);
            make.height.mas_equalTo(22);
            make.top.equalTo(self.visitUserBgView.mas_bottom).mas_offset(20);
        }];
    }
    return _visitLab;
}
/** nobleLab */
-(UILabel *)nobleLab{
    if (!_nobleLab) {
        _nobleLab = [UILabel new];
        _nobleLab.textAlignment = 1;
        _nobleLab.textColor = GCColor_Text1;
        _nobleLab.font = GCFont_Regular(16);
        [self addSubview:_nobleLab];
        [_nobleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(self);
            make.height.mas_equalTo(22);
            make.top.equalTo(self.visitLab.mas_bottom).mas_offset(83);
        }];
    }
    return _nobleLab;
}
/** openNobleBtn */
-(UIButton *)openNobleBtn{
    if (!_openNobleBtn) {
        _openNobleBtn = [UIButton new];
        _openNobleBtn.titleLabel.font = GCFont_Regular(16);
        GCViewRadius(_openNobleBtn, 10);
        [_openNobleBtn setTitle:@"立即开通" forState:0];
        [_openNobleBtn setTitleColor:UIColor.whiteColor forState:0];
        [_openNobleBtn setBackgroundColor:GCColor_Main];
        [_openNobleBtn addTarget:self action:@selector(openNobleClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_openNobleBtn];
        [_openNobleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.nobleLab.mas_bottom).mas_offset(16);
            make.height.mas_equalTo(50);
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
        }];
    }
    return _openNobleBtn;
}
#pragma mark -- aciton

// 开通贵族
-(void)openNobleClicked:(UIButton *)button{
    !self.didHistoryNobleActionHandle ?: self.didHistoryNobleActionHandle();
}
-(UIImage *)coreBlurImage:(UIImage *)image withBlurNumber:(CGFloat)blur
{
   CIContext *context = [CIContext contextWithOptions:nil];
   CIImage *inputImage= [CIImage imageWithCGImage:image.CGImage];
   //设置filter
   CIFilter *filter = [CIFilter filterWithName:@"CIGaussianBlur"];
   [filter setValue:inputImage forKey:kCIInputImageKey]; [filter setValue:@(blur) forKey: @"inputRadius"];
   //模糊图片
   CIImage *result=[filter valueForKey:kCIOutputImageKey];
   CGImageRef outImage=[context createCGImage:result fromRect:[result extent]];
   UIImage *blurImage=[UIImage imageWithCGImage:outImage];
   CGImageRelease(outImage);
   return blurImage;
}
@end
