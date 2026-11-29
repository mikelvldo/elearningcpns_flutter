/// Nama koleksi & field Firestore (satu tempat agar tidak ada typo string).
///
/// Struktur database:
///
///   categories/{categoryId}            name
///   instructors/{instructorId}         name
///   courses/{courseId}                 title, summary, description, level,
///                                      category_id, category_name,
///                                      instructor_id, instructor_name,
///                                      lesson_count, total_duration_seconds,
///                                      sort_order, updated_at
///     lessons/{lessonId}  (subkoleksi) order, title, description,
///                                      video_url, duration_seconds
///   users/{uid}                        name, email, role, updated_at
///     tryout_results/{id} (subkoleksi) tryout_id, tryout_title, score_twk,
///                                      score_tiu, score_tkp, max_score, passed,
///                                      answered_count, total_questions,
///                                      duration_used_seconds, timed_out,
///                                      finished_at
///   tryouts/{tryoutId}                 title, subtitle, description, order,
///                                      duration_minutes, twk_count, tiu_count,
///                                      tkp_count, passing_twk, passing_tiu,
///                                      passing_tkp, is_published, updated_at
///     questions/{questionId} (subkoleksi) order, section (twk|tiu|tkp),
///                                      category, text, explanation,
///                                      options: [{text, score}]
///
/// `category_name` dan `instructor_name` di dokumen course sengaja disalin
/// (denormalisasi): Firestore tidak punya JOIN, dan layar daftar course
/// cukup dengan 1 query.
class FirestorePaths {
  FirestorePaths._();

  static const categories = 'categories';
  static const instructors = 'instructors';
  static const courses = 'courses';
  static const lessons = 'lessons'; // subkoleksi di dalam courses/{id}
  static const users = 'users';
  static const tryouts = 'tryouts';
  static const tryoutQuestions = 'questions'; // subkoleksi di tryouts/{id}
  static const tryoutResults = 'tryout_results'; // subkoleksi di users/{uid}
}

class FirestoreFields {
  FirestoreFields._();

  // Umum
  static const name = 'name';
  static const updatedAt = 'updated_at';

  // Course
  static const title = 'title';
  static const summary = 'summary';
  static const description = 'description';
  static const level = 'level';
  static const categoryId = 'category_id';
  static const categoryName = 'category_name';
  static const instructorId = 'instructor_id';
  static const instructorName = 'instructor_name';
  static const lessonCount = 'lesson_count';
  static const totalDurationSeconds = 'total_duration_seconds';
  static const sortOrder = 'sort_order';

  // Lesson
  static const order = 'order';
  static const videoUrl = 'video_url';
  static const durationSeconds = 'duration_seconds';

  // User
  static const email = 'email';
  static const role = 'role';

  // Tryout
  static const subtitle = 'subtitle';
  static const durationMinutes = 'duration_minutes';
  static const twkCount = 'twk_count';
  static const tiuCount = 'tiu_count';
  static const tkpCount = 'tkp_count';
  static const passingTwk = 'passing_twk';
  static const passingTiu = 'passing_tiu';
  static const passingTkp = 'passing_tkp';
  static const isPublished = 'is_published';

  // Soal tryout
  static const section = 'section';
  static const category = 'category';
  static const text = 'text';
  static const explanation = 'explanation';
  static const options = 'options';
  static const score = 'score';

  // Hasil tryout
  static const tryoutId = 'tryout_id';
  static const tryoutTitle = 'tryout_title';
  static const scoreTwk = 'score_twk';
  static const scoreTiu = 'score_tiu';
  static const scoreTkp = 'score_tkp';
  static const maxScore = 'max_score';
  static const passed = 'passed';
  static const answeredCount = 'answered_count';
  static const totalQuestions = 'total_questions';
  static const durationUsedSeconds = 'duration_used_seconds';
  static const timedOut = 'timed_out';
  static const finishedAt = 'finished_at';
}
