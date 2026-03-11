//
//  GCUserInfoSignatureCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "QX9_GCUserInfoSignatureCell_MY7.h"
#import "TagListView.h"
#import "GCPublic.h"


@interface QX9_GCUserInfoSignatureCell_MY7 ()

//数据
@property (nonatomic, strong) id  data;


/// 签名
@property (nonatomic, strong) UILabel * signatureLab;

/// 显示未设置描述
@property (nonatomic, strong) UILabel * desLab;

@property (nonatomic, strong)UIView *containerV;

@end


@implementation QX9_GCUserInfoSignatureCell_MY7

/// 设置数据
/// @param text 数据
/// @param hasRealText 是否有真实的数据，NO：需要显示默认的文本
- (void)setCellText:(NSString *)text title:(NSString *)title hasRealText:(BOOL)hasRealText{
    self.titleLab.text = title;
    //self.rightArrowImgV.hidden = YES;
    
    self.signatureLab.text = text;
    BOOL hasText = hasRealText;
    self.signatureLab.text = hasText?text:@"添加个性签名，交友成功率提高2倍";
    
    if (hasText) {
        self.signatureLab.textColor = GCColor_Text1;
    } else {
        self.signatureLab.textColor = GCColor_Text4;
    }
    // 去填写
  //  self.desLab.hidden = hasText;
   // self.canEdit = NO;
    
   
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
       // self.contentView.backgroundColor = [UIColor redColor];
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    
    //[self.contentView addSubview:self.containerV];
    
    [self.cornerView addSubview:self.containerV];
    [self.containerV mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo(self.contentView.mas_top).offset(0);
        make.top.equalTo(self.titleLab.mas_bottom).offset(12);
        make.bottom.equalTo(self.cornerView.mas_bottom).offset(-10);
        make.left.offset(12);
        make.right.offset(-12);
    }];
    
    [self.containerV addSubview:self.signatureLab];
    [self.signatureLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.containerV.mas_top).offset(15);
        make.left.offset(22);
        make.right.offset(-22);
        make.bottom.offset(-15);
    }];
    self.desLab.hidden = YES;
    self.rightArrowImgV.hidden = YES;
    
}

#pragma mark- Getting

- (UILabel *)signatureLab {
    if (!_signatureLab) {
        _signatureLab = [[UILabel alloc] init];
        _signatureLab.textColor = Color(@"##333333");
        _signatureLab.font = Fnt(10);
        _signatureLab.numberOfLines = 0;
        _signatureLab.textAlignment = NSTextAlignmentCenter;
        
    }
    return _signatureLab;
}

- (UILabel *)desLab {
   if (!_desLab) {
       _desLab = [[UILabel alloc] init];
       _desLab.textColor = GCColor_Text3;
       _desLab.font = Fnt(10);
       _desLab.hidden = YES;
       _desLab.text = @"去填写";
   }
   return _desLab;
}


- (UIView *)containerV
{
    if(!_containerV){
        _containerV = UIView.new;
        //_containerV.backgroundColor = Color(@"#FFF6F9"];
       // _containerV.backgroundColor = Color(@"#FFF4F3");
        _containerV.backgroundColor = [UIColor clearColor];
    }
    return _containerV;
}
@end
