//
//  GCEditInfoIntroduceTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoIntroduceTableViewCell_MY7.h"

@interface QX9_GCEditInfoIntroduceTableViewCell_MY7 ()
/** 签名 */
@property (nonatomic, strong) UILabel *introduceLab;
/** 图片1（最多两张） */
@property (nonatomic, strong) UIImageView *picImg1;
/** 图片2（最多两张） */
@property (nonatomic, strong) UIImageView *picImg2;
@end

@implementation QX9_GCEditInfoIntroduceTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI

-(void)configSubviews{
    // 主标题
    self.mainLab.font = GCFont_Semibold(16);
    // 主标题
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(16);
//        make.bottom.mas_equalTo(-16);
        make.height.mas_equalTo(22);
        make.width.mas_lessThanOrEqualTo(100);
    }];
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(20);
        make.centerY.equalTo(self.mainLab.mas_centerY);
    }];
    // 自我介绍
//    [self.introduceLab mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.mas_equalTo(self.mainLab.mas_bottom).mas_offset(12);
//        make.left.mas_equalTo(16);
//        make.right.mas_equalTo(-16);
//        make.height.mas_greaterThanOrEqualTo(14);
//        make.bottom.mas_equalTo(-16);
//    }];
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(20);
        make.centerY.equalTo(self.mainLab.mas_centerY);
    }];
    // 奖励
    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.mainLab.mas_right).mas_offset(14);
        make.height.mas_equalTo(20);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.right.mas_lessThanOrEqualTo(-(104 + 4));
    }];
    // 分割线
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.height.mas_equalTo(0.5);
        make.bottom.right.mas_equalTo(self.contentView);
    }];
    // 箭头
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.mainLab.mas_centerY);
        make.width.height.mas_equalTo(22);
    }];
}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    
    // 审核状态
    if (itemModel.isReview) {
        self.subLab.textColor = GCColor_Text4;
    }
    else{
        self.subLab.textColor = GCColor_Main;
        
    }
    self.subLab.text = itemModel.subTitle;
    
    if (itemModel.desc.length) {
        self.introduceLab.textColor = GCColor_Text1;
        NSDictionary *introduce = [NSDictionary dictionaryWithJson:itemModel.desc deleteSpecialChar:YES];
     
        NSString * content;
        NSString * pic1Url;
        NSString * pic2Url;
        if (introduce[@"text"]) {
            content = introduce[@"text"];
            self.introduceLab.text = content;
        }
        if (introduce[@"pic1"]) {
            pic1Url = introduce[@"pic1"];
            [self.picImg1 sd_setImageWithURL:[NSURL URLWithString:[pic1Url gc_imageUrlWithQuality:60]]];
        }
        if (introduce[@"pic2"]) {
            pic2Url = introduce[@"pic2"];
            [self.picImg2 sd_setImageWithURL:[NSURL URLWithString:[pic2Url gc_imageUrlWithQuality:60]]];
        }
        // 只有文本
        if (content.length && !pic1Url.length && !pic2Url.length) {
            // 自我介绍
            [self.introduceLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.mas_equalTo(self.mainLab.mas_bottom).mas_offset(12);
                make.left.mas_equalTo(16);
                make.right.mas_equalTo(-16);
                make.height.mas_greaterThanOrEqualTo(14);
                make.bottom.mas_equalTo(-16);
            }];
        }
        // 只有一张图片
        else if (content.length && pic1Url.length && !pic2Url.length){
            // 自我介绍
            [self.introduceLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.mas_equalTo(self.mainLab.mas_bottom).mas_offset(12);
                make.left.mas_equalTo(16);
                make.right.mas_equalTo(-16);
                make.height.mas_greaterThanOrEqualTo(14);
                
            }];
            // 图片1
            [self.picImg1 mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerX.equalTo(self.contentView);
                make.top.equalTo(self.introduceLab.mas_bottom).mas_offset(10);
                make.width.mas_equalTo(155);
                make.height.mas_equalTo(185);
                make.bottom.mas_equalTo(-22);
            }];
        }
        // 两张图片
        else if (content.length && pic1Url.length && pic2Url.length){
            // 自我介绍
            [self.introduceLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.mas_equalTo(self.mainLab.mas_bottom).mas_offset(12);
                make.left.mas_equalTo(16);
                make.right.mas_equalTo(-16);
                make.height.mas_greaterThanOrEqualTo(14);
            }];
            // 图片1
            [self.picImg1 mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerX.equalTo(self.contentView);
                make.top.equalTo(self.introduceLab.mas_bottom).mas_offset(10);
                make.width.mas_equalTo(155);
                make.height.mas_equalTo(185);
            }];
            // 图片2
            [self.picImg2 mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerX.equalTo(self.contentView);
                make.top.equalTo(self.picImg1.mas_bottom).mas_offset(10);
                make.width.mas_equalTo(155);
                make.height.mas_equalTo(185);
                make.bottom.mas_equalTo(-22);
            }];
        }
    }
    else{
        // 自我介绍
        self.introduceLab.text = itemModel.introduceDefString;
        self.introduceLab.textColor = GCColor_Text4;
        [self.introduceLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(self.mainLab.mas_bottom).mas_offset(12);
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.height.mas_greaterThanOrEqualTo(14);
            make.bottom.mas_equalTo(-16);
        }];
    }
}

#pragma mark -- lazy
/** introduceLab */
-(UILabel *)introduceLab{
    if (!_introduceLab) {
        _introduceLab = [UILabel new];
        _introduceLab.textColor = GCColor_Text4;
        _introduceLab.font = GCFont_Regular(12);
        _introduceLab.numberOfLines = 0;
        [self.contentView addSubview:_introduceLab];
    }
    return _introduceLab;
}
/** picImg1 */
-(UIImageView *)picImg1{
    if (!_picImg1) {
        _picImg1 = [UIImageView new];
        GCViewRadius(_picImg1, 8);
        _picImg1.contentMode = UIViewContentModeScaleAspectFill;
        [self.contentView addSubview:_picImg1];
    }
    return _picImg1;
}
/** picImg2 */
-(UIImageView *)picImg2{
    if (!_picImg2) {
        _picImg2 = [UIImageView new];
        GCViewRadius(_picImg2, 8);
        _picImg2.contentMode = UIViewContentModeScaleAspectFill;
        [self.contentView addSubview:_picImg2];
    }
    return _picImg2;
}
@end
