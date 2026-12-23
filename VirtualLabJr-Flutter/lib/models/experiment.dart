enum ExperimentStatus { notStarted, inProgress, completed }

class Experiment {
  final String id;
  final String title;
  final String category;
  final String description;
  final String route;
  final String icon;
  final String duration;
  final int? chemTabIndex;
  final ExperimentStatus status;

  const Experiment({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.route,
    required this.icon,
    this.duration = '5 min',
    this.chemTabIndex,
    this.status = ExperimentStatus.notStarted,
  });

  Experiment copyWith({ExperimentStatus? status}) {
    return Experiment(
      id: id,
      title: title,
      category: category,
      description: description,
      route: route,
      icon: icon,
      duration: duration,
      chemTabIndex: chemTabIndex,
      status: status ?? this.status,
    );
  }
}
