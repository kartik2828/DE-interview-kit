- [ ]  Write a Python program to check if two strings are anagrams.
- [ ]  Reverse a string without using slicing ([::-1]).
- [ ]  Find the first non-repeating character in a string.
- [ ]  Write a function to flatten a nested list.
- [ ]  Implement a basic LRU (Least Recently Used) cache.
- [ ]  Find duplicates in a list and return them without using extra space.

# BLIND - 75

| Hash Map | Two Pointers | Sliding Window | Binary Search | Stack | Linked List | Trees | Heap / Priority Queue | Intervals | Greedy | Backtracking | Trie | Graphs | 1-D DP | 2-D DP | Bit Manipulation | Math & Geometry |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Two Sum | Valid Palindrome | Best Time to Buy and Sell Stock | Binary Search | Valid Parentheses | Reverse Linked List | Maximum Depth of Binary Tree | Kth Largest Element in an Array | Insert Interval | Maximum Subarray | Combination Sum | Implement Trie (Prefix Tree) | Number of Islands | Climbing Stairs | Unique Paths | Number of 1 Bits | Rotate Image |
| Contains Duplicate | 3Sum | Longest Substring Without Repeating Characters | Search in Rotated Sorted Array | Min Stack | Merge Two Sorted Lists | Same Tree |  | Merge Intervals | Jump Game | Word Search |  | Clone Graph | House Robber | Longest Common Subsequence | Counting Bits | Spiral Matrix |
| Valid Anagram | Container With Most Water | Longest Repeating Character Replacement |  | Evaluate Reverse Polish Notation | Linked List Cycle | Invert Binary Tree |  | Non-overlapping Intervals |  |  |  | Pacific Atlantic Water Flow | House Robber II |  | Reverse Bits | Set Matrix Zeroes |
| Group Anagrams |  | Minimum Window Substring |  | Generate Parentheses | Remove Nth Node From End of List | Subtree of Another Tree |  | Meeting Rooms |  |  |  | Course Schedule | Longest Increasing Subsequence |  |  | Happy Number |
| Top K Frequent Elements |  | Permutation in String |  | Daily Temperatures | Reorder List | Validate Binary Search Tree |  | Meeting Rooms II |  |  |  | Graph Valid Tree | Decode Ways |  |  |  |
| Product of Array Except Self |  |  |  |  | Merge K Sorted Lists | Kth Smallest Element in a BST |  |  |  |  |  | Number of Connected Components in an Undirected Graph | Coin Change |  |  |  |
| Longest Consecutive Sequence |  |  |  |  | LRU Cache | Lowest Common Ancestor of a BST |  |  |  |  |  |  | Maximum Product Subarray |  |  |  |
|  |  |  |  |  |  | Binary Tree Level Order Traversal |  |  |  |  |  |  | Word Break |  |  |  |
|  |  |  |  |  |  | Serialize and Deserialize Binary Tree |  |  |  |  |  |  |  |  |  |  |
|  |  |  |  |  |  | Validate Binary Tree |  |  |  |  |  |  |  |  |  |  |

---

# DSA ASKED IN DATA ENGINEER INTERVIEWS (3.5 YOE)

<aside>
🎯

Collected from public interview reports, DE interview guides and candidate write-ups (list at the bottom). LinkedIn posts need a login, so I could not read them directly. Where a question is also commonly shared on LinkedIn, it is covered by the same public sources.

</aside>

## How to read this section

- [ ]  **★★** means the question was reported in 3 or more separate sources. Must do.
- [ ]  **★** means it was reported in 2 sources. Do it after the ★★ ones.
- [ ]  No star means one source only, or a company-specific question.
- [ ]  **B75** means it is already in your Blind 75 table above, so you can skip re-solving it from scratch.
- [ ]  **✅** means it is already in the first 6 questions at the top of this page.
- [ ]  Source tags: SDE = Start Data Engineering DSA series, DV = DataVidhya (LinkedIn and Microsoft DE guides), LI = Glassdoor and Medium LinkedIn DE reports, DBX = Databricks DE guides, AMZ = Amazon DE reports, WMT = Walmart DE guides, TIG = Tiger Analytics DE guide, MG = Meta and Google DE coding reports, GD = Glassdoor and Naukri candidate reports (includes a few general SWE reports from HashedIn, Intuit and Walmart where the same question shows up in DE loops), SVC = IT services guides (LTIMindtree, PwC, Accenture, Deloitte), DD = DataDriven DE Python problem sets, TDE = Towards Data Engineering DSA list, IQ = Interview Query, Dataquest and InterviewBit Python DE guides, SC = SpaceComplexity DE prep guide.

## Where to spend your time

<aside>
📊

| **Priority** | **Topic / Pattern** | **Share (Est.)** | **Difficulty** |
| --- | --- | --- | --- |
| **1** | Array & HashMap | ~60% | Easy–Medium |
| **2** | Strings | ~20% | Easy–Medium |
</aside>

| Priority | Category | Why it matters for DE |
| --- | --- | --- |
| 1 | Array and HashMap | Group by, dedupe and lookup, the same idea as hash aggregation and hash joins in Spark |
| 2 | Strings | Parsing, cleaning and matching text |
| 3 | Two Pointers | Sorted data, merging, in-place work |
| 4 | Sliding Window | Time-series windows, throughput, sessions |
| 5 | Prefix Sum and Kadane | Running totals and range queries |
| 6 | Binary Search and Sorting | Sorted partitions and lookups |
| 7 | Stack, Queue, Linked List | Basics asked in screening rounds |

---

Your Trimmed, High-ROI DE Checklist (34 Questions Total)

#### 1. <u>Array</u> and HashMap (13)

- [ ]  **Two Sum** (return indices) + **Unique pairs variant** + **Too large for memory** (external sort / chunking discussion)
- [ ]  **Contains Duplicate** & **Find all duplicates**
- [ ]  **Remove duplicates while keeping original order**
- [ ]  **Count element/word frequency & return Top N** / **Top K Frequent Elements**
- [ ]  **Caller-command records:** build counter per caller & return top K with alphabetical tie-break
- [ ]  **Group Anagrams**
- [ ]  **Longest Consecutive Sequence** ($O(n)$)
- [ ]  **Find the missing number** ($0$ to $n$)
- [ ]  **Find the second largest distinct element** (one pass)
- [ ]  **Intersection of two lists** & **Merge two dictionaries**
- [ ]  **Rotate array right by $k$ steps**

#### 2. Strings (7)

- [ ]  **Valid Anagram** & **Find all anagrams of a word in a list**
- [ ]  **Check palindrome** (without built-in helpers) & **Reverse string** (without slicing)
- [ ]  **First non-repeating character** & **First repeating character**
- [ ]  **Longest contiguous repetition** (earliest on ties)
- [ ]  **Return all bigrams** of a sentence in order
- [ ]  **Reorder Data in Log Files** (custom sort keys)

#### 3. Two Pointers (4)

- [ ]  **Valid Palindrome** (alphanumeric + case-insensitive)
- [ ]  **Two Sum on sorted array**
- [ ]  **Merge two sorted arrays** + **Merge two sorted iterators using a generator** (no full memory load)
- [ ]  **Remove duplicates from a sorted array in place**

#### 4. Sliding Window (4)

- [ ]  **Longest Substring Without Repeating Characters**
- [ ]  **Best Time to Buy and Sell Stock**
- [ ]  **Maximum sum subarray of size K** & **Longest substring with at most K distinct characters**
- [ ]  **Max events in a 60-second window + 30-minute session grouping**

#### 5. Prefix Sum & Kadane (3)

- [ ]  **Maximum Subarray (Kadane's)**
- [ ]  **Subarray Sum Equals K** (prefix sum + hash map)
- [ ]  **Subarray with a given sum** (positive numbers)

#### 6. Binary Search, Sorting & Stack (3)

- [ ]  **Binary Search** & **First/Last position of target** + **Search in Rotated Sorted Array**
- [ ]  **Multi-key sort** (priority ascending, created time descending) + **Merge Sort** (know how it powers external disk sorting)
- [ ]  **Valid Parentheses**
