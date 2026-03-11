//
//  QX9_GCVideoTitleHeaderView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/5/29.
//

#import "QX9_GCVideoTitleHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCVideoTitleHeaderView_MY7 ()

@property (nonatomic,strong)UILabel *titleLabel;
@property (nonatomic,strong)UIButton *desBtn;


@end

@implementation QX9_GCVideoTitleHeaderView_MY7

- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        [self.contentView addSubview:self.titleLabel];
        self.contentView.backgroundColor = UIColor.whiteColor;
        [self setupView];
        
    }
    return self;
}


- (void)setupView
{
    [self.contentView addSubview:self.titleLabel];
    [self.contentView addSubview:self.desBtn];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView);
        make.left.equalTo(self.contentView.mas_left).offset(16);
        make.height.equalTo(@(20));
    }];
    
    [self.desBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView);
        make.right.equalTo(self.contentView.mas_right).offset(-16);
        make.top.equalTo(self.contentView.mas_top);
        make.bottom.equalTo(self.contentView.mas_bottom);
    }];
    
}

- (void)reloadSection:(NSString *)title
{
    self.titleLabel.text = title;
}

#pragma mark -getter

- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Bold(16);
        _titleLabel.textColor = GCColor_Text1;
    }
    return _titleLabel;
}

- (UIButton *)desBtn
{
    if(!_desBtn){
        _desBtn = UIButton.new;
        [_desBtn addTarget:self action:@selector(ruleActions) forControlEvents:UIControlEventTouchUpInside];
        [_desBtn setTitle:@"查看范例 >" forState:UIControlStateNormal];
        _desBtn.titleLabel.font = GCFont_Regular(14);
        [_desBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        _desBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    }
    return _desBtn;
}

#pragma mark - actions

- (void)ruleActions
{
    if(self.checkExmpleHandler) self.checkExmpleHandler();
}

@end
