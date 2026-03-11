//
//  GCNewCommentTableViewCell.m
//  GCMoment
//
//  Created by Apple on 2024/12/31.
//

#import "GCNewCommentTableViewCell.h"
#import "GCPublic.h"
@interface GCNewCommentTableViewCell ()
@property(nonatomic,strong)UIButton *rightBtn;
@property(nonatomic,strong)UIButton *leftBtn;
@property(nonatomic,strong)UIImageView *headView;
@property(nonatomic,strong)UIImageView *leftView;
@property(nonatomic,strong)UIImageView *midView;
@property(nonatomic,strong)UIImageView *rightView;
@property(nonatomic,strong)UILabel *nameLabel;
@property(nonatomic,strong)UILabel *contenLabel;
@end
@implementation GCNewCommentTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

+ (instancetype)cellWithTableView:(UITableView *)tableView;
{
    static NSString *ID = @"GCNewCommentTableViewCell";
    GCNewCommentTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:ID];
    if (cell == nil) {
        cell = [[GCNewCommentTableViewCell alloc]initWithStyle:0 reuseIdentifier:ID];
        
    }
    return cell;
    
}
-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if(self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]){
        [self initSubViews];
    }
    return self;
}

+ (float)getCell:(QX9_GCMomentModel_MY7 *)model{
    
    float topH = 8+40+10;
    float contentH = [model.text boundingRectWithSize:CGSizeMake(Screen_W-88, CGFLOAT_MAX) options:NSStringDrawingUsesFontLeading|NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:12]} context:nil].size.height+10;
    float ww = (Screen_W-68-20-8*2)/3.0;
    float picH = model.pictures.count?ww+10:0;
    return topH+contentH+picH;
}

-(void)setModel:(QX9_GCMomentModel_MY7 *)model{
    _model = model;
    [self.headView sd_setImageWithURL:[NSURL URLWithString:model.owner.avatar]];
    self.nameLabel.text = model.owner.nickname;
    self.contenLabel.text = model.text;
    self.leftView.image = [UIImage new];
    self.midView.image = [UIImage new];
    self.rightView.image = [UIImage new];
    if(model.pictures.count>0){
        GCPhotoModel *picModel = model.pictures[0];
        [self.leftView sd_setImageWithURL:[NSURL URLWithString:picModel.src]];
    }
    if(model.pictures.count>1){
        GCPhotoModel *picModel = model.pictures[1];
        [self.midView sd_setImageWithURL:[NSURL URLWithString:picModel.src]];
    }
    if(model.pictures.count>2){
        GCPhotoModel *picModel = model.pictures[2];
        [self.rightView sd_setImageWithURL:[NSURL URLWithString:picModel.src]];
    }
}


- (void)initSubViews{
    self.selectedBackgroundView = [UIView new];
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    self.backgroundColor = [UIColor whiteColor];
    self.contentView.backgroundColor = [UIColor whiteColor];
    
    
    UIImageView *headView = [[UIImageView alloc]initWithFrame:CGRectMake(20, 8, 40, 40)];
    [self.contentView addSubview:headView];
    headView.contentMode = UIViewContentModeScaleAspectFill;
    headView.layer.cornerRadius = 4;
    headView.layer.masksToBounds = YES;
    self.headView = headView;
    
    UILabel *nameLabel = [[UILabel alloc]init];
    [self.contentView addSubview:nameLabel];
    [nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(headView.mas_centerY);
        make.left.equalTo(headView.mas_right).offset(8);
    }];
    nameLabel.textAlignment = NSTextAlignmentLeft;
    nameLabel.font = [UIFont systemFontOfSize:14];
    nameLabel.textColor = UIColor.blackColor;
    self.nameLabel = nameLabel;
    
    UILabel *contentLabel = [[UILabel alloc]init];
    [self.contentView addSubview:contentLabel];
    [contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headView.mas_bottom).offset(10);
        make.left.equalTo(headView.mas_right).offset(8);
        make.right.equalTo(@-20);
    }];
    contentLabel.textAlignment = NSTextAlignmentLeft;
    contentLabel.font = [UIFont systemFontOfSize:12];
    contentLabel.textColor = UIColorHex(0x333333);
    contentLabel.numberOfLines = 0;
    self.contenLabel = contentLabel;
    
    float ww = (Screen_W-68-20-8*2)/3.0;
    self.leftView = [self imageIconView];
    [self.leftView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentLabel.mas_bottom).offset(10);
        make.left.equalTo(headView.mas_right).offset(8);
        make.size.mas_equalTo(CGSizeMake(ww, ww));
    }];
    
    self.midView = [self imageIconView];
    [self.midView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentLabel.mas_bottom).offset(10);
        make.left.equalTo(self.leftView.mas_right).offset(8);
        make.size.mas_equalTo(CGSizeMake(ww, ww));
    }];
    
    self.rightView = [self imageIconView];
    [self.rightView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentLabel.mas_bottom).offset(10);
        make.left.equalTo(self.midView.mas_right).offset(8);
        make.size.mas_equalTo(CGSizeMake(ww, ww));
    }];
    
    
}

- (UIImageView *)imageIconView{
    
    UIImageView *imgView = [[UIImageView alloc]init];
    [self.contentView addSubview:imgView];
    imgView.contentMode = UIViewContentModeScaleAspectFill;
    imgView.layer.cornerRadius = 8;
    imgView.layer.masksToBounds = YES;
    
    return imgView;
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
