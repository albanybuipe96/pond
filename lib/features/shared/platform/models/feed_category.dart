/// Which Hacker News list the feed shows. Shared because settings stores the
/// choice and feed fetches by it. Mapping to API paths is the feed's job.
enum FeedCategory { top, newest, best, ask, show, jobs }