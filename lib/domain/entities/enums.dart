enum PersonnelStatus { active, vacation, leave, out, rotationalRest, training, companyDutyOfficer, custom }

enum PostMatchMode { rank, dutyRole }

enum ShiftConfigMode { evenDistribution, manual, custom }

enum AvailabilityMode { unavailable, availableOnly }

enum ShiftStatus { scheduled, ongoing, completed }

enum SwapRequestStatus { pending, approved, rejected }

extension PersonnelStatusX on PersonnelStatus {
  String get label {
    switch (this) {
      case PersonnelStatus.active:
        return '在岗';
      case PersonnelStatus.vacation:
        return '休假';
      case PersonnelStatus.leave:
        return '请假';
      case PersonnelStatus.out:
        return '外出';
      case PersonnelStatus.rotationalRest:
        return '轮休';
      case PersonnelStatus.training:
        return '训练';
      case PersonnelStatus.companyDutyOfficer:
        return '连值班员';
      case PersonnelStatus.custom:
        return '自定义';
    }
  }

  String get description {
    switch (this) {
      case PersonnelStatus.active:
        return '在岗人员可正常参与排哨。若需限制值班窗口，可开启仅可用时段。';
      case PersonnelStatus.vacation:
        return '休假期间全天不可排哨。请设置休假日期范围。';
      case PersonnelStatus.leave:
        return '请假期间全天不可排哨。请设置请假日期范围。';
      case PersonnelStatus.out:
        return '外出期间在指定日期和时间段内不可排哨。';
      case PersonnelStatus.rotationalRest:
        return '轮休期间按周期重复的指定时间段不可排哨。';
      case PersonnelStatus.training:
        return '训练期间按周期重复的指定时间段不可排哨。';
      case PersonnelStatus.companyDutyOfficer:
        return '连值班员状态下不参与本周的排哨。';
      case PersonnelStatus.custom:
        return '自定义状态，需填写状态名称。不参与排哨。';
    }
  }
}

extension PostMatchModeX on PostMatchMode {
  String get label {
    switch (this) {
      case PostMatchMode.rank:
        return '军衔匹配';
      case PostMatchMode.dutyRole:
        return '职责匹配';
    }
  }
}

extension ShiftConfigModeX on ShiftConfigMode {
  String get label {
    switch (this) {
      case ShiftConfigMode.evenDistribution:
        return '均分';
      case ShiftConfigMode.manual:
        return '手动';
      case ShiftConfigMode.custom:
        return '自定义';
    }
  }
}

extension ShiftStatusX on ShiftStatus {
  String get label {
    switch (this) {
      case ShiftStatus.scheduled:
        return '已排班';
      case ShiftStatus.ongoing:
        return '进行中';
      case ShiftStatus.completed:
        return '已完成';
    }
  }
}

extension SwapRequestStatusX on SwapRequestStatus {
  String get label {
    switch (this) {
      case SwapRequestStatus.pending:
        return '待审批';
      case SwapRequestStatus.approved:
        return '已批准';
      case SwapRequestStatus.rejected:
        return '已拒绝';
    }
  }
}
