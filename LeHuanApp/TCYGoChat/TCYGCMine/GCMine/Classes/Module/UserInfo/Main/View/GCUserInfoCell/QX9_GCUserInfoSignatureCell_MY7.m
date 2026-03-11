//
//  GCUserInfoSignatureCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "QX9_GCUserInfoSignatureCell_MY7.h"
#import "TagListView.h"
#import <GCPublic/GCPublic.h>


@interface QX9_GCUserInfoSignatureCell_MY7 ()

//数据
@property (nonatomic, strong) id  data;


/// 签名
@property (nonatomic, strong) UILabel * signatureLab;

/// 显示未设置描述
@property (nonatomic, strong) UILabel * desLab;


@end


@implementation QX9_GCUserInfoSignatureCell_MY7

/// 设置数据
/// @param text 数据
/// @param hasRealText 是否有真实的数据，NO：需要显示默认的文本
- (void)setCellText:(NSString *)text title:(NSString *)title hasRealText:(BOOL)hasRealText{
    self.titleLab.text = title;
    
    BOOL hasText = hasRealText;
    self.signatureLab.text = hasText?text:@"添加个性签名，交友成功率提高2倍";
    if (hasText) {
        self.signatureLab.textColor = GCColor_Text1;
    } else {
        self.signatureLab.textColor = GCColor_Text4;
    }
    // 去填写
    self.desLab.hidden = hasText;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    [self.contentView addSubview:self.signatureLab];
    [self.signatureLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(12);
        make.left.offset(16);
        make.right.offset(-16);
        make.bottom.offset(-30);
    }];
    
    [self.contentView addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.rightArrowImgV.mas_left);
        make.centerY.equalTo(self.titleLab);
    }];
}

#pragma mark- Getting

- (UILabel *)signatureLab {
    if (!_signatureLab) {
        _signatureLab = [[UILabel alloc] init];
        _signatureLab.textColor = GCColor_Text1;
        _signatureLab.font = GCFont_Regular(14);
        _signatureLab.numberOfLines = 0;
    }
    return _signatureLab;
}

- (UILabel *)desLab {
   if (!_desLab) {
       _desLab = [[UILabel alloc] init];
       _desLab.textColor = GCColor_Text3;
       _desLab.font = GCFont_Regular(12);
       _desLab.hidden = YES;
       _desLab.text = @"去填写";
   }
   return _desLab;
}
@end
